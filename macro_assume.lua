local function computeStep(baseValue)
    local assumed = GUF_ASSUME(baseValue, 16)
    local result = assumed * 4 + 8
    return result
end
local output = computeStep(16)
print(output)