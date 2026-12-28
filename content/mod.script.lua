function data()
    return {
        runFn = function(captureParams, configDict, allModParams)
            local setIndustrialCapacity = function(value)
                if type(value) ~= "table" then
                    return
                end

                for key, child in pairs(value) do
                    if key == "industrialCapacity" and type(child) == "number" then
                        value[key] = 40
                    elseif type(child) == "table" then
                        setIndustrialCapacity(child)
                    end
                end
            end

            addModifier("loadConstruction", function(fileName, constructionData)
                setIndustrialCapacity(constructionData)
                return constructionData
            end)

            addModifier("loadScript", function(fileName, scriptData)
                if type(scriptData) == "table" then
                    if scriptData.RequiredWorkersFractionForBoost ~= nil then
                        scriptData.RequiredWorkersFractionForBoost = 0.25
                    end
                end

                return scriptData
            end)
        end
    }
end
