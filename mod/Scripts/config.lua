local Config = {}

-- The executor still refuses to run unless a Feed Box actor reports server
-- authority. Clients may keep the mod installed without submitting moves.
Config.ENABLE_TRANSFERS = true

-- Resolve one box per game-thread callback, but keep planning and transfer
-- cooldowns on the existing five-second cadence. At two boxes per second an
-- eleven-box base completes a rotation in about 5.5 seconds without grouping
-- several reflected inventory reads into one frame.
Config.SNAPSHOT_TICK_MS = 500
Config.SNAPSHOT_BOXES_PER_TICK = 1
Config.BALANCE_INTERVAL_MS = 5000
Config.MAX_ITEMS_PER_REQUEST = 1000
Config.INITIAL_READINESS_PASSES = 8
Config.CHANGE_READINESS_PASSES = 3
Config.ROUTE_COOLDOWN_PASSES = 12

-- Performance instrumentation remains available for game-update diagnostics,
-- but is disabled in production to avoid a log line every balance pass.
Config.ENABLE_PERF_LOGGING = false
Config.PERF_LOG_THRESHOLD_MS = 5

-- Change-driven diagnostics for investigating retained Feed Box actors. Keep
-- disabled in release builds; local diagnostic builds may enable them without
-- changing participation or transfer behavior.
Config.ENABLE_STALE_BOX_DEBUG_LOGGING = false
Config.STALE_BOX_DEBUG_REMINDER_TICKS = 120

-- Include the refrigerated late-game Feed Box as another vanilla feed box.
Config.INCLUDE_COOLED_FEED_BOX = true

return Config
