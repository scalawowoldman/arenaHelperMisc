local _, ns = ...

ns.defaults = {
    debug = false,
    cvars = {
        enabled = true,
        classColors = true,
        friendlyNameOnly = true,
        unitFilter = true,
        scale = true,
        horizontalScale = 1,
        verticalScale = 2.7,
        selectedScale = 1.87,
        minScale = 1.29,
        maxScale = 1.29,
        minAlpha = 0.9,
        occludedAlpha = 0.4,
        overlapH = 0.76,
        overlapV = 0.75,
        hideBlizzardPlayerAuras = true,
    },
    plates = {
        enabled = true,
        classicTexture = true,
        width = 168,
        boxHeight = 51,
        healthHeight = 10.8,
        hideCastText = true,
        healthText = true,
        arenaId = true,
        arenaIdScale = 1.9,
        arenaSpec = true,
        enemyClassIcon = true,
        enemyClassIconSize = 22,
        targetIndicator = true,
        targetIndicatorSize = 28,
        totemIndicator = true,
        totemIconSize = 32,
        hideNonHunterPets = true,
        friendlyNameGreen = true,
        friendlyClassIcon = true,
        friendlyClassIconSize = 40,
    },
    auras = {
        enemyBig = true,
        enemyBigSize = 39,
        enemyBigMax = 5,
        enemyBigCC = true,
        enemyBigDefensive = true,
        enemyBigImportant = true,
        enemyBigDisarm = true,
        friendlyCC = true,
        friendlyCCSize = 33,
        friendlyCCMax = 4,
        lifebloomIcon = false,
        enemyBigGap = 4,
        enemyBigY = 0,
        friendlyCCX = 2,
        friendlyCCY = 0,
        enemyPurgeable = false,
    },
    sounds = {
        pack = "xyk150",
        everywhere = false,
        kingsbane = true,
        colossusSmash = true,
        feint = true,
        grounding = true,
        psyfiend = true,
        alterTimeDown = true,
        personal = true,
        healerCC = true,
    },
    healerCC = {
        enabled = true,
        size = 45,
        x = 0,
        y = -200,
        text = true,
    },
    dr = {
        enabled = true,
        size = 24,
        setCVar = true,
        anchor = "BOTTOM",
        x = 0,
        y = -4,
    },
    raidCC = {
        enabled = true,
        size = 32,
        raidSize = 40,
        anchor = "CENTER",
        x = 0,
        y = 0,
    },
    raidDebuffs = {
        enabled = true,
        size = 24,
        max = 3,
        x = 2,
        y = 2,
    },
    trinket = {
        enabled = true,
        size = 28,
        x = 2,
        y = 0,
    },
    raidHots = {
        mode = "custom",
        size = 20,
        max = 6,
        x = -2,
        y = 2,
    },
    classBuff = {
        enabled = true,
        size = 35,
    },
    portrait = {
        enabled = true,
        player = true,
        target = true,
        focus = true,
        pet = true,
    },
    personal = {
        enabled = true,
        size = 40,
        x = 0,
        y = 180,
    },
    arenaOffensive = {
        enabled = true,
        size = 30,
    },
}

ns.SCHEMA = 4

function ns.Migrate(store)
    local profile = store.profile
    local schema = store.schema or 0
    if schema < 1 and profile.cvars.horizontalScale == 1.4 then
        profile.cvars.horizontalScale = 0.98
    end
    if schema < 2 then
        profile.cvars.horizontalScale = 1
    end
    if schema < 3 and profile.raidHots.mode == "blizzard" then
        profile.raidHots.mode = "custom"
    end
    if schema < 4 then
        profile.auras.lifebloomIcon = false
    end
    store.schema = ns.SCHEMA
end
