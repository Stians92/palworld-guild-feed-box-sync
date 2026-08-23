package.path = "mod/Scripts/?.lua;" .. package.path

local Policy = require("runtime_policy")

local Defs = {
    RAW_FOOD_TYPE_B = { [47] = true },
    PREPARED_FOOD_TYPE_B = { [51] = true },
    RAW_FOOD_FILTER_ID = "Food",
    PREPARED_FOOD_FILTER_IDS = { Meal = true },
}

local function equal(actual, expected, label)
    assert(actual == expected, string.format("%s: expected %s, got %s",
        label, tostring(expected), tostring(actual)))
end

equal(Policy.boxAcceptsItem(false, {}, 47, Defs), false,
    "unknown filter state rejects raw destination")
equal(Policy.boxAcceptsItem(false, {}, 51, Defs), false,
    "unknown filter state rejects prepared destination")
equal(Policy.boxAcceptsItem(true, {}, 47, Defs), true,
    "successful empty deny list accepts raw item")
equal(Policy.boxAcceptsItem(true, {}, 51, Defs), true,
    "successful empty deny list accepts prepared item")
equal(Policy.boxAcceptsItem(true, { Food = true }, 47, Defs), false,
    "raw deny identifier rejects raw item")
equal(Policy.boxAcceptsItem(true, { Food = true }, 51, Defs), true,
    "raw deny identifier permits prepared item")
equal(Policy.boxAcceptsItem(true, { Meal = true }, 47, Defs), true,
    "meal deny identifier permits raw item")
equal(Policy.boxAcceptsItem(true, { Meal = true }, 51, Defs), false,
    "meal deny identifier rejects prepared item")
equal(Policy.boxAcceptsItem(true, { Food = true, Meal = true }, 47, Defs), false,
    "both identifiers reject raw item")
equal(Policy.boxAcceptsItem(true, { Food = true, Meal = true }, 51, Defs), false,
    "both identifiers reject prepared item")

local cooldowns = { expired = 10, boundary = 12, active = 13, malformed = "later" }
Policy.pruneExpiredCooldowns(cooldowns, 12)
equal(cooldowns.expired, nil, "expired cooldown pruned")
equal(cooldowns.boundary, nil, "boundary cooldown pruned")
equal(cooldowns.active, 13, "active cooldown retained")
equal(cooldowns.malformed, nil, "malformed cooldown pruned")

local selectedKeys, nextCursor = Policy.selectSnapshotKeys(
    { "box-a", "box-b", "box-c", "box-d", "box-e" }, 4, 3)
equal(table.concat(selectedKeys, ","), "box-d,box-e,box-a",
    "snapshot selection wraps in stable order")
equal(nextCursor, 2, "snapshot cursor advances after wrapped selection")

selectedKeys, nextCursor = Policy.selectSnapshotKeys({ "box-a", "box-b" }, 5, 3)
equal(table.concat(selectedKeys, ","), "box-a,box-b",
    "snapshot selection visits each box at most once per tick")
equal(nextCursor, 1, "oversized cursor and batch normalize deterministically")

selectedKeys, nextCursor = Policy.selectSnapshotKeys({}, 7, 3)
equal(#selectedKeys, 0, "empty snapshot selection has no keys")
equal(nextCursor, 1, "empty snapshot selection resets cursor")

equal(Policy.snapshotSetIsFresh({ 0, 1, 2, 3, 4 }, 5, 3), true,
    "recent full snapshot rotation is fresh")
equal(Policy.snapshotSetIsFresh({ 0, 1, 2, 3 }, 5, 3), false,
    "missing box snapshot is stale")
equal(Policy.snapshotSetIsFresh({ 0, 1, 2, 3, math.huge }, 5, 3), false,
    "unbounded snapshot age is stale")
equal(Policy.snapshotSetIsFresh({ 0, 1, 2, 3, 6 }, 5, 3), false,
    "snapshot outside freshness window is stale")

equal(Policy.readinessPassTarget(false, 8, 3), 8,
    "initial world uses conservative readiness target")
equal(Policy.readinessPassTarget(true, 8, 3), 3,
    "live box-set change uses shorter readiness target")
equal(Policy.readinessPassTarget(true, 8, 0), 1,
    "invalid readiness target fails closed to at least one pass")

equal(Policy.boxParticipationFailure(true, true, true, "guild", true, 6), nil,
    "fully resolved base box participates")
equal(Policy.boxParticipationFailure(true, false, true, nil, true, 6), "base-invalid",
    "stranded box outside a base is excluded")
equal(Policy.boxParticipationFailure(true, true, true, nil, true, 6), "guild-unresolved",
    "box without guild ownership is excluded")
equal(Policy.boxParticipationFailure(true, true, true, "guild", true, 0), "slots-empty",
    "box without an initialized inventory is excluded")

local pending = {
    itemId = "Baked_Berries",
    destinationCountBefore = 10,
    sourceCountBefore = 20,
}

equal(Policy.transferOutcome(pending,
    { itemId = "Baked_Berries", count = 11 },
    { itemId = "Baked_Berries", count = 20 }), "applied",
    "destination increase verifies transfer")
equal(Policy.transferOutcome(pending,
    { itemId = "Baked_Berries", count = 10 },
    { itemId = "Baked_Berries", count = 19 }), "applied",
    "source decrease verifies transfer when destination was consumed")
equal(Policy.transferOutcome(pending,
    { itemId = "None", count = 0 },
    { itemId = "None", count = 0 }), "applied",
    "emptied source verifies transfer")
equal(Policy.transferOutcome(pending,
    { itemId = "Baked_Berries", count = 10 },
    { itemId = "Baked_Berries", count = 20 }), "cooldown",
    "unchanged endpoints cool route down")
equal(Policy.transferOutcome(pending, nil, nil), "cooldown",
    "missing endpoint snapshots cool route down")
equal(Policy.transferOutcome(pending,
    { itemId = "Red_Berries", count = 11 },
    { itemId = "Baked_Berries", count = 20 }), "cooldown",
    "unrelated destination item does not verify transfer")

print("runtime_behavior_spec.lua: all tests passed")
