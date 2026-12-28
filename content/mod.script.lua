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
        end
    }
end
