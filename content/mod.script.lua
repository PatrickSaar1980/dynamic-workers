function data()
    return {
        runFn = function(captureParams, configDict, allModParams)
            addModifier("loadScript", function(fileName, scriptData)
                if type(scriptData) == "table"
                    and type(scriptData.updateFn) == "function" then
                    local originalUpdateFn = scriptData.updateFn

                    scriptData.updateFn = function(captureParams, params)
                        local result = originalUpdateFn(captureParams, params)
                        local fieldConfig =
                            captureParams
                            and captureParams.fieldConfig
                        local modules =
                            params
                            and params.modules

                        if fieldConfig
                            and type(fieldConfig.fields) == "table"
                            and type(modules) == "table"
                            and type(result) == "table"
                            and type(result.subconstructions) == "table" then
                            local activeFieldModules = 0
                            for _ in pairs(modules) do
                                activeFieldModules = activeFieldModules + 1
                            end

                            for _, subconstruction in ipairs(result.subconstructions) do
                                if type(subconstruction) == "table" then
                                    local personCapacity =
                                        subconstruction.personCapacity
                                    if personCapacity
                                        and personCapacity.type == "INDUSTRIAL" then
                                        personCapacity.capacity =
                                            activeFieldModules * 4
                                    end
                                end
                            end
                        end

                        return result
                    end
                end

                return scriptData
            end)

            addModifier("loadGameScript", function(fileName, gameScriptData)
                if type(fileName) == "string"
                    and string.find(fileName, "industry_workers%.gs") ~= nil
                    and type(gameScriptData) == "table" then
                    if type(gameScriptData.updateScript) == "table" then
                        gameScriptData.updateScript.fileName =
                            "worker_fix_1::/industries/industry_workers.script@update"
                    end
                    if type(gameScriptData.handleEventScript) == "table" then
                        gameScriptData.handleEventScript.fileName =
                            "worker_fix_1::/industries/industry_workers.script@handleEvent"
                    end
                end
                return gameScriptData
            end)
        end
    }
end
