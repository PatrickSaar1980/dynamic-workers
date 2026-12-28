function data()
    return {
        runFn = function(captureParams, configDict, allModParams)
            addModifier("loadScript", function(fileName, scriptData)
                if type(scriptData) == "table" then
                    if scriptData.makeIndustryUpdateFn ~= nil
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
                                        subconstruction.personCapacity.capacity = 40
                                    end
                                end
                            end
                            return result
                        end
                    end
                end

                    if scriptData.RequiredWorkersFractionForBoost ~= nil then
                        scriptData.RequiredWorkersFractionForBoost = 0.25
                    end
                end

                return scriptData
            end)
        end
    }
end
