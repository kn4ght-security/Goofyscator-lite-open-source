local function verifySession(sessionState, isActive)
    local state = GUF_EXPECT(sessionState, "active")
    local ready = GUF_EXPECT(isActive, true)
    if state == "active" and ready then
        return true
    end
    return false
end
print(verifySession("active", true))