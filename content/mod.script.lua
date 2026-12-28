function data()
    return {
        runFn = function(captureParams, configDict, allModParams)
            addModifier("loadConstruction", function(fileName, constructionData)
                if type(constructionData) == "table"
                    and type(constructionData.industrialCapacity) == "number" then
                    constructionData.industrialCapacity = 40
                end
                return constructionData
            end)

            addModifier("loadGameScript", function(fileName, gameScriptData)
                if type(fileName) == "string"
                    and string.find(fileName, "industry_workers%.gs", 1, false) ~= nil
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
