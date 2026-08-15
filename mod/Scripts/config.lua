local Config = {}

-- The executor still refuses to run unless a Feed Box actor reports server
-- authority. Clients may keep the mod installed without submitting moves.
Config.ENABLE_TRANSFERS = true

-- Resolve only a few boxes per game-thread callback, but keep planning and
-- transfer cooldowns on the existing five-second cadence.
Config.SNAPSHOT_TICK_MS = 1000
Config.SNAPSHOT_BOXES_PER_TICK = 3
Config.BALANCE_INTERVAL_MS = 5000
Config.MAX_ITEMS_PER_REQUEST = 500
Config.FULL_DISCOVERY_EVERY_TICKS = 60
Config.READINESS_PASSES = 8
Config.ROUTE_COOLDOWN_PASSES = 12

-- Performance instrumentation remains available for game-update diagnostics,
-- but is disabled in production to avoid a log line every balance pass.
Config.ENABLE_PERF_LOGGING = false
Config.PERF_LOG_THRESHOLD_MS = 5

-- Include the refrigerated late-game Feed Box as another vanilla feed box.
Config.INCLUDE_COOLED_FEED_BOX = true

return Config
