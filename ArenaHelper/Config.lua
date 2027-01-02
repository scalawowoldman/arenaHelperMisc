local _, ns = ...

ns.defaults = {
    debug = false,
    language = "auto",
    cvars = {
        enabled = true,
        classColors = true,
        friendlyNameOnly = true,
        unitFilter = true,
        scale = true,
        horizontalScale = 1,
        verticalScale = 2.7,
        selectedScale = 2.21,
        minScale = 1.3,
        maxScale = 1.32,
        minAlpha = 0.9,
        occludedAlpha = 0.4,
        overlapH = 0.76,
        overlapV = 0.75,
        hideBlizzardPlayerAuras = true,
    },
    plates = {
        enabled = true,
        classicTexture = true,
        width = 213,
        boxHeight = 51,
        healthHeight = 12,
        hideCastText = true,
        healthText = true,
        arenaId = true,
        arenaIdScale = 1.9,
        castId = true,
        castIdSize = 16,
        castLine = true,
        castLineSize = 10,
        arenaSpec = true,
        enemyClassIcon = true,
        enemyClassIconSize = 22,
        targetIndicator = true,
        targetIndicatorSize = 28,
        totemIndicator = true,
        totemIconSize = 37,
        hideNonHunterPets = true,
        friendlyNameGreen = true,
        friendlyClassIcon = true,
        friendlyClassIconSize = 40,
    },
    auras = {
        enemyBig = true,
        enemyBigSize = 26,
        enemyBigMax = 5,
        enemyBigCC = true,
        enemyBigDefensive = true,
        enemyBigImportant = true,
        enemyBigDisarm = true,
        friendlyCC = true,
        friendlyCCSize = 32,
        friendlyCCMax = 4,
        lifebloomIcon = false,
        enemyBigGap = 4,
        enemyBigY = -9,
        friendlyCCX = 2,
        friendlyCCY = 0,
        enemyPurgeable = false,
        purgeMode = "auto",
        purgeSize = 24,
        purgeMax = 3,
        purgeX = 0,
        purgeY = 30,
    },
    sounds = {
        pack = "xyk150",
        everywhere = false,
        kingsbane = true,
        colossusSmash = true,
        feint = true,
        grounding = true,
        darkTransformation = true,
        devastatingWind = true,
        trinket = true,
        shadowmeld = true,
        stoneform = true,
        fireblood = true,
        willOfTheForsaken = true,
        everyMan = true,
        sanctuary = true,
        feralFrenzy = true,
        naturesSwiftness = true,
        havoc = true,
        interruptSuccess = true,
        groupGeneral = true,
        groupWarrior = true,
        groupPaladin = true,
        groupDeathKnight = true,
        groupRogue = true,
        groupDruid = true,
        groupShaman = true,
        groupPriest = true,
        groupWarlock = true,
        groupMage = true,
        customEnemy = "",
        customFriendly = "",
        customSound = "PS_Alert",
        psyfiend = true,
        alterTimeDown = true,
        personal = true,
        healerCC = true,
    },
    interrupts = {
        enabled = true,
        lockout = true,
        size = 26,
        x = 4,
        y = 6,
    },
    castDecode = {
        enabled = true,
        number = true,
        spellFirst = false,
        gap = 0.15,
    },
    healerCC = {
        enabled = true,
        size = 100,
        x = 0,
        y = 170,
        text = true,
    },
    dr = {
        enabled = true,
        size = 24,
        setCVar = true,
        anchor = "BOTTOM",
        x = -115,
        y = 48,
    },
    enemyTargets = {
        enabled = true,
    },
    raidDebuffs = {
        enabled = true,
        other = "important",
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
        extraIds = "",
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
}

ns.SCHEMA = 6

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
    if schema < 5 then
        profile.auras.purgeMode = "auto"
    end
    if schema < 6 then
        profile.sounds.pack = "xyk150"
    end
    store.schema = ns.SCHEMA
end
