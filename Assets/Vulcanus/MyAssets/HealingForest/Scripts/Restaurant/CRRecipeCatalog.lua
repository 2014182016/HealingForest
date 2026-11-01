-- Camping Restaurant foundation. Server factory; no automatic gameplay.
---@class CRRecipeCatalog: MetaTables
---@type CRRecipeCatalog: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CRRecipeCatalog"
end

-- Project recipe data from design section 5. No cooking or payout execution.
---@param _dependencies table
---@return table
function this.Create(_dependencies)
    local api = {}
    ---@return table
    function api.List()
        return {
            HerbGrilledFish = {
                id="HerbGrilledFish", displayName="허브 생선구이",
                ingredients={Fish=1, Herb=1}, portions=1, basePricePerPortion=40,
                steps={"Prepare", "Grill", "Plate"}, qualityWeights={Prepare=0.3, Grill=0.7}
            },
            ClamSoup = {
                id="ClamSoup", displayName="조개탕",
                ingredients={Clam=3}, basicSupplies={Water=true}, portions=3, basePricePerPortion=15,
                steps={"Stir", "ServeBowl"}, qualityWeights={Stir=1}, sharedPotQuality=true
            }
        }
    end
    return api
end
