local entity_util = ug_require "::/scripts/entity_util.tl"
local industry_productivity_util = ug_require "::/industries/industry_productivity_util.tl"

industry_productivity_util.RequiredWorkersFractionForBoost = 0.25

local KeepHistoryCount = 40

local updateIndustryProductivity = function(entity, numVisitors)
    local shouldBeBoosted =
        industry_productivity_util.isIndustryWorkersBoosted(entity, numVisitors)
    local isBoosted =
        industry_productivity_util.getIndustryProductivity(entity) > 1.0

    if shouldBeBoosted ~= isBoosted then
        local newProductivity =
            shouldBeBoosted
            and industry_productivity_util.getPersonCapacityPotentialBoost(entity)
            or 1.0
        local newModifiers = api.type.StockList.Modifiers.new()
        newModifiers.productivity = newProductivity
        api.cmd.sendCommand(
            api.cmd.makeStockListSetModifiersCmd(entity, newModifiers)
        )
    end
end

local ret = {
    update = function(_userParams, state, dt)
        if not state:hasEventSubscriptions() then
            state:subscribeToEvent("OnToArriveAtDestination")
        end
        if dt == 0.0 then
            return
        end

        local state2 = state:get()
        if not state2 or not state2.industriesState then
            return
        end

        local gameTime =
            api.engine.getComponent(
                api.engine.util.getWorld(),
                api.type.ComponentType.GAME_TIME
            )
        local cutoffTime =
            gameTime.gameTime - industry_productivity_util.workersTimeIntervalMax
        local stateChanged = false

        for entity, industryState in pairs(state2.industriesState) do
            if api.engine.entityExists(entity)
                and api.engine.getComponent(entity, api.type.ComponentType.PERSON_CAPACITY)
                and not api.engine.getComponent(entity, api.type.ComponentType.TOWN_BUILDING) then
                local hasPendingVisitors =
                    industryState.pendingVisitors
                    and #industryState.pendingVisitors > 0
                local lastVisitorValid =
                    industryState.lastVisitors == nil
                    or #industryState.lastVisitors == 0
                    or industryState.lastVisitors[#industryState.lastVisitors].time >= cutoffTime

                if hasPendingVisitors or not lastVisitorValid then
                    local pendingVisitors = industryState.pendingVisitors or {}
                    table.sort(pendingVisitors, function(a, b)
                        return a.time > b.time
                    end)

                    industryState.lastVisitors = industryState.lastVisitors or {}
                    industryState.pendingVisitors = {}
                    local newLastVisitors = pendingVisitors

                    for i = 1, #industryState.lastVisitors do
                        local currentVisitor = industryState.lastVisitors[i]
                        if currentVisitor.time < cutoffTime
                            or #newLastVisitors >= KeepHistoryCount then
                            break
                        end

                        local foundPendingVisitor = false
                        for _, pendingVisitor in ipairs(pendingVisitors) do
                            if entity_util.entityEquals(
                                pendingVisitor.entity,
                                currentVisitor.entity
                            ) then
                                foundPendingVisitor = true
                                break
                            end
                        end

                        if not foundPendingVisitor then
                            table.insert(newLastVisitors, currentVisitor)
                        end
                    end

                    industryState.lastVisitors = newLastVisitors
                    updateIndustryProductivity(entity, #newLastVisitors)
                    stateChanged = true
                end
            else
                state2.industriesState[entity] = nil
                stateChanged = true
            end
        end

        if stateChanged then
            state:set(state2)
        end
    end,

    handleEvent = function(_userParams, state, _src, id, name, param)
        if id == "SimPersonSystem" and name == "OnToArriveAtDestination" then
            local state2 = nil
            local entities = param.entities

            for _, entity in ipairs(entities) do
                local simPerson =
                    api.engine.getComponent(
                        entity,
                        api.type.ComponentType.SIM_PERSON
                    )
                local traveledByLines =
                    simPerson.lastMoveMode
                    == api.type["enum"].MoveMode.LINES

                if simPerson.targetOrAtEntity >= 0
                    and traveledByLines
                    and not api.engine.getComponent(
                        simPerson.targetOrAtEntity,
                        api.type.ComponentType.TOWN_BUILDING
                    )
                    and api.engine.getComponent(
                        simPerson.targetOrAtEntity,
                        api.type.ComponentType.PERSON_CAPACITY
                    ) then
                    local gameTime =
                        api.engine.getComponent(
                            api.engine.util.getWorld(),
                            api.type.ComponentType.GAME_TIME
                        )

                    if state2 == nil then
                        state2 = state:get()
                    end
                    if not state2.industriesState then
                        state2.industriesState = {}
                    end

                    local industryState =
                        state2.industriesState[simPerson.targetOrAtEntity]
                    if not industryState then
                        industryState = {
                            lastVisitors = {},
                            pendingVisitors = {},
                        }
                        state2.industriesState[simPerson.targetOrAtEntity] =
                            industryState
                    end

                    local pendingVisitors =
                        industryState.pendingVisitors or {}
                    pendingVisitors[#pendingVisitors + 1] = {
                        time = gameTime.gameTime,
                        entity = entity_util.makeEntityAndRevision(entity),
                    }
                    industryState.pendingVisitors = pendingVisitors
                end
            end

            if state2 then
                state:set(state2)
            end
        end
    end,
}

function data()
    return {
        update = ret.update,
        handleEvent = ret.handleEvent,
    }
end
