local function getTier(score)
    local classify = GUF_CFF(function(points)
        if points >= 100 then
            return "gold"
        elseif points >= 50 then
            return "silver"
        end
        return "bronze"
    end)
    return classify(score)
end
print(getTier(85))