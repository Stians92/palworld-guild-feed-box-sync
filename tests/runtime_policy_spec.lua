local path = "mod/Scripts/main.lua"
local file = assert(io.open(path, "rb"))
local source = file:read("*a")
file:close()

assert(source:find("LoopInGameThreadWithDelay(Config.SNAPSHOT_TICK_MS", 1, true),
    "runtime loop must use the amortized snapshot interval")
assert(not source:find("LoopInGameThreadWithDelay(Config.BALANCE_INTERVAL_MS", 1, true),
    "runtime must not resolve every box in a five-second callback")
assert(not source:find("LoopAsync", 1, true),
    "runtime must not execute Lua on UE4SS's async thread")
assert(not source:find("ExecuteInGameThread(", 1, true),
    "runtime must not queue a second game-thread callback from its loop")
assert(not source:find("FindAllOf", 1, true),
    "runtime must use stream-in hooks instead of global object scans")

print("runtime_policy_spec.lua: all tests passed")
