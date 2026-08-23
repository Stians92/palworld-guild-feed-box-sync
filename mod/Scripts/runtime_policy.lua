local Policy = {}

function Policy.boxAcceptsItem(filterReadValid, filterOff, itemTypeB, defs)
    if not filterReadValid then return false end
    if next(filterOff or {}) == nil then return true end
    if defs.RAW_FOOD_TYPE_B[itemTypeB] then
        if filterOff[defs.RAW_FOOD_FILTER_ID] then return false end
        for filterId in pairs(filterOff) do
            if filterId ~= defs.RAW_FOOD_FILTER_ID
                and not defs.PREPARED_FOOD_FILTER_IDS[filterId] then return false end
        end
        return true
    end
    if defs.PREPARED_FOOD_TYPE_B[itemTypeB] then
        for filterId in pairs(filterOff) do
            if defs.PREPARED_FOOD_FILTER_IDS[filterId] then return false end
            if filterId ~= defs.RAW_FOOD_FILTER_ID then return false end
        end
        return true
    end
    -- A filtered container plus unknown item metadata is not a safe target.
    return false
end

function Policy.pruneExpiredCooldowns(cooldowns, currentPass)
    for route, expiryPass in pairs(cooldowns) do
        if type(expiryPass) ~= "number" or expiryPass <= currentPass then
            cooldowns[route] = nil
        end
    end
end

function Policy.selectSnapshotKeys(sortedKeys, cursor, perTick)
    local keyCount = type(sortedKeys) == "table" and #sortedKeys or 0
    if keyCount == 0 then return {}, 1 end

    cursor = type(cursor) == "number" and math.floor(cursor) or 1
    cursor = ((cursor - 1) % keyCount) + 1
    perTick = type(perTick) == "number" and math.max(0, math.floor(perTick)) or 0

    local selected = {}
    local selectedCount = math.min(perTick, keyCount)
    for offset = 0, selectedCount - 1 do
        table.insert(selected, sortedKeys[((cursor + offset - 1) % keyCount) + 1])
    end
    local nextCursor = ((cursor + selectedCount - 1) % keyCount) + 1
    return selected, nextCursor
end

function Policy.snapshotSetIsFresh(ages, boxCount, perTick)
    if type(ages) ~= "table" or type(boxCount) ~= "number"
        or type(perTick) ~= "number" or boxCount <= 0 or perTick <= 0 then
        return false
    end
    if #ages ~= boxCount then return false end

    local maximumAge = 2 * (boxCount / perTick + 1)
    for _, age in ipairs(ages) do
        if type(age) ~= "number" or age < 0 or age >= maximumAge then return false end
    end
    return true
end

function Policy.readinessPassTarget(hasReachedReadiness, initialPasses, changePasses)
    local target = hasReachedReadiness and changePasses or initialPasses
    if type(target) ~= "number" or target < 1 then return 1 end
    return math.floor(target)
end

function Policy.boxParticipationFailure(actorValid, baseValid, containerValid,
    guildKey, snapshotValid, slotCount)
    if not actorValid then return "actor-invalid" end
    if not baseValid then return "base-invalid" end
    if not containerValid then return "container-invalid" end
    if guildKey == nil then return "guild-unresolved" end
    if not snapshotValid then return "snapshot-invalid" end
    if type(slotCount) ~= "number" or slotCount <= 0 then return "slots-empty" end
    return nil
end

function Policy.transferOutcome(pending, destinationSlot, sourceSlot)
    if type(pending) ~= "table" then return "cooldown" end

    local destinationIncreased = type(destinationSlot) == "table"
        and destinationSlot.itemId == pending.itemId
        and type(destinationSlot.count) == "number"
        and type(pending.destinationCountBefore) == "number"
        and destinationSlot.count > pending.destinationCountBefore
    if destinationIncreased then return "applied" end

    if type(sourceSlot) ~= "table" or type(pending.sourceCountBefore) ~= "number" then
        return "cooldown"
    end

    local sourceCountAfter
    if sourceSlot.itemId == pending.itemId then
        if type(sourceSlot.count) ~= "number" then return "cooldown" end
        sourceCountAfter = sourceSlot.count
    elseif sourceSlot.itemId ~= nil then
        -- The observed slot no longer contains the transferred item, so its
        -- count at this location is zero even if another item filled the slot.
        sourceCountAfter = 0
    else
        return "cooldown"
    end

    if sourceCountAfter < pending.sourceCountBefore then return "applied" end
    return "cooldown"
end

return Policy
