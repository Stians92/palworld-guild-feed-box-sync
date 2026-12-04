# Steam Workshop release notes

## Suggested listing

**Title:** Guild Feed Box Sync

**Short description:** Run food production from one main base and automatically
distribute it among your guild's existing Feed Boxes.

**Description:**

[h1]Centralize your food production[/h1]

Run your food production from one main base instead of building farms and
kitchens at every outpost. Guild Feed Box Sync automatically distributes that
food among your guild's existing Feed Boxes, helping keep remote bases
supplied.

It uses the normal Feed Boxes you already have rather than adding a special
building or shared container.

[h1]How it works[/h1]

If your guild has 1,000 baked berries across four eligible Feed Boxes, the mod
will gradually move them toward 250 berries in each box. Every food item is
balanced separately. When an amount cannot be divided evenly, some boxes will
simply contain one extra item.

[h1]Features[/h1]

[list]
[*]Works with both normal and refrigerated Feed Boxes.
[*]Syncs food between boxes at the same base and at different bases owned by the
same guild.
[*]Respects each box's Ingredients and Food filter settings.
[*]Respects full boxes, available slots, and normal stack limits.
[*]Uses the existing Feed Box inventory and interface.
[*]Adds no building, recipe, technology unlock, or separate shared inventory.
[/list]

[h1]Balancing behavior[/h1]

Food is moved in steps rather than all at once. The mod checks every five
seconds and moves up to 1,000 items at a time, so a large collection can take a
little while to settle. Syncing normally begins about 40 seconds after loading a
world. Building or destroying a Feed Box uses a shorter 10–15 second readiness
check after the initial startup.

[h1]Installation[/h1]

[olist]
[*]Subscribe to [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3625223587]UE4SS[/url].
[*]Subscribe to Guild Feed Box Sync.
[*]Enable both under [b]Options > Mod Management[/b], then restart Palworld.
[/olist]

[b]Co-op:[/b] Install Guild Feed Box Sync on the player hosting the world. Other
players are intended to join without installing it and should continue to see
ordinary Feed Boxes. This has not yet been confirmed with an unmodded guest, so
multiplayer support should be considered experimental in version 0.4.1.

Windows dedicated-server files are included, but dedicated-server use and
servers containing multiple guilds have not yet been tested.

[h1]Test status[/h1]

[h2]Tested in single-player[/h2]

[list]
[*]Normal and refrigerated Feed Boxes
[*]Distant bases
[*]Ingredient-only and prepared-food-only filters
[*]Full boxes and unavailable slots
[*]Building and destroying boxes
[*]Restarting with an existing imbalance
[*]Pals eating while food is being balanced
[/list]

[h2]Not yet verified[/h2]

[list]
[*]An unmodded guest joining a modded co-op host
[*]Multiple guilds on one server
[*]Windows dedicated-server runtime
[/list]

[hr][/hr]

[h1]Source code and support[/h1]

[url=https://github.com/Stians92/palworld-guild-feed-box-sync]Source code, user guide, bug reports, and releases on GitHub[/url]

## Uploader handoff

1. Run `.\tools\package.ps1` and confirm it completes successfully.
2. Install and start the official Pocketpair Palworld Mod Uploader while Steam
   is running and logged into an account that owns Palworld.
3. Set its Workshop content directory to
   `steamapps/workshop/content/1623730`.
4. Choose **Create New Mod**, select **Lua**, and allow the uploader to create a
   numeric Workshop item directory and its `.workshop.json` file.
5. Copy the contents of `dist/GuildFeedBox-<Version>-workshop/` into that numeric
   directory. Preserve the uploader-created `.workshop.json` file.
6. In Palworld, enable the dependency and local Guild Feed Box Sync item under
   **Options > Mod Management**, restart, and perform a final smoke test.
7. Choose **Upload To Steam**, enter the change note below, then initially set
   the item visibility to **Hidden**.
8. On the Workshop page, set UE4SS item `3625223587` as a required item and
   verify the `UE4SS`, `Gameplay`, and `Utilities` tags.
9. Add screenshots showing ordinary Feed Boxes, normal inventory interaction,
   and ingredient/prepared-food filter behavior.
10. Subscribe to the hidden item, remove or disable the local development copy,
    and smoke-test the actual subscribed installation before making it public.

**0.4.0 change note:** Further reduces frame-time spikes by replacing global
Feed Box scans with event-driven discovery and spreading inventory snapshots
across game-thread callbacks. Live construction and destruction now use a
shorter readiness check, transfer verification handles transient box state more
safely, and each request can move up to 1,000 items.

**0.4.1 change note:** Fixes synchronization becoming permanently stuck when a
base was deconstructed but its Feed Boxes were left standing. Feed Boxes outside
an active base are now ignored without blocking other bases, are picked up again
if a base is rebuilt around them, and pending transfers recover safely when a
box becomes ineligible.

**0.4.2 change note:** Fixes a crash when loading a world with UE4SS 4.0.0,
the version the UE4SS Workshop item updated to in December 2026. Thanks to
SirViver for diagnosing the cause.

Every future upload must change the `Version` string in `mod/Info.json` before
building the package.

Official references:

- [Palworld server mod setup](https://docs.palworldgame.com/settings-and-operation/mod/)
- [Palworld Mod Uploader package format](https://github.com/pocketpairjp/PalworldModUploader/blob/main/PalworldModUploader/docs/en/02-Package.md)
- [Palworld Mod Uploader workflow](https://github.com/pocketpairjp/PalworldModUploader/blob/main/PalworldModUploader/docs/en/03-ModUploader.md)

## Test status

Verified in single-player:

- Normal and refrigerated boxes can both send and receive.
- New stacks and existing stacks balance without duplicating items.
- Large deficits move in batches of 1,000.
- Ingredient and prepared-food filters are respected and update live.
- Full and incompatible destinations are skipped.
- Distant bases balance while unloaded from the player's immediate area.
- Restart recovery, construction, destruction, Pal consumption, and extended
  runtime completed without observed transfer errors.

Not yet verified:

- Unmodded client connected to a modded Steam listen host.
- Multiple guilds sharing one server.
- Fairness under simultaneous demand from multiple guilds.
- Windows dedicated-server runtime.
