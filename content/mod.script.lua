function data()
    return {
        runFn = function(captureParams, configDict, allModParams)
            local modParams = allModParams and allModParams[getCurrentModId()]
            local destinationWeight = 8.0
            if modParams and modParams["workerFix.destinationWeight"] ~= nil then
                destinationWeight = modParams["workerFix.destinationWeight"]
            end

            addModifier("loadScript", function(fileName, scriptData)
                if type(scriptData) == "table"
                    and type(scriptData.makeIndustryUpdateFn) == "function" then
                    local originalMakeIndustryUpdateFn = scriptData.makeIndustryUpdateFn

                    scriptData.makeIndustryUpdateFn = function(generatedData)
                        local originalUpdateFn = originalMakeIndustryUpdateFn(generatedData)
                        return function(updateCaptureParams, updateParams)
                            local result = originalUpdateFn(updateCaptureParams, updateParams)
                            if type(result) == "table" and type(result.subconstructions) == "table" then
                                for _, subconstruction in ipairs(result.subconstructions) do
                                    if type(subconstruction) == "table"
                                        and type(subconstruction.personCapacity) == "table"
                                        and subconstruction.personCapacity.type == "INDUSTRIAL" then
                                        subconstruction.personCapacity.destinationWeight = destinationWeight
                                    end
                                end
                            end
                            return result
                        end
                    end
                end

                return scriptData
            end)
        end
    }
end
