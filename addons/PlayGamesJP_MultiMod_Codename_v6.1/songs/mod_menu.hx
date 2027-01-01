// ============================================================================
//  PlayGamesJP - CODENAME v6.1 ("Community Multi-Mod Edition")
//  Universal: Codename Engine (HScript PlayState Song Script)
//  8 Klassen (Q / E Navigation) | Echte Pause | Save-Manager (FlxG.save.data)
//  Speicherort: mods/PlayGamesJP_MultiMod_Codename/songs/mod_menu.hx
// ============================================================================

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxPoint;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import funkin.backend.FunkinText;
import funkin.backend.system.Conductor;
import funkin.backend.utils.CoolUtil;
import funkin.game.PlayState;
import funkin.options.Options;

// ----------------------------------------------------------------------------
//  Status-, UI- & Layout-Variablen
// ----------------------------------------------------------------------------
var menuCam = null;
var uiReady = false;
var menuOpen = false;
var activeTab = 0;       // 0..7 (8 Klassen)
var selectedIndex = 0;   // 0..n-1
var hoveredTab = -1;

var resetFeedbackActive = false;
var presetFeedbackActive = false;
var chaosFeedbackActive = false;
var skipFwdFeedback = null;
var skipBackFeedback = null;

var panelX = 24;
var panelY = 12;
var panelW = 584;
var headerH = 52;
var tabBarY1 = 70;  // panelY + headerH + 6
var tabH = 24;
var tabBarY2 = 98;  // tabBarY1 + tabH + 4
var tabW = 138;
var tabGap = 4;
var tabX = [];
var tabY = [];

var maxRows = 11;
var listStartY = 130; // tabBarY2 + tabH + 8
var rowH = 24;
var rowStep = 27;
var footerY = 429;    // listStartY + (maxRows * rowStep) + 2
var footerH = 28;
var panelH = 445;     // (footerY + footerH) - panelY
var slideOffset = -55;

// Geschwindigkeiten (NICHT gespeichert -> immer neutral beim Songstart)
var playbackRates = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
var playbackLabels = ["0.5x", "0.75x", "1.0x", "1.25x", "1.5x", "2.0x"];
var playbackIndex = 2;
var playbackModified = false;

var arrowSpeedValues = [null, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0];
var arrowSpeedLabels = ["Standard", "1.5", "2.0", "2.5", "3.0", "3.5", "4.0"];
var arrowSpeedIndex = 0;
var defaultSongSpeed = 1.0;

// Gespeicherte Regler (0-basiert)
var botAccLabels = ["100% Perfekt", "95% Pro", "88% Menschlich"];
var botAccColors = [0xFF39FF14, 0xFF00F0FF, 0xFFFFD700];
var botAccIndex = 0;

var drainLabels = ["Aus (0.0)", "Standard", "Leicht (0.015)", "Mittel (0.035)", "Stark (0.065)", "Extrem (0.12)"];
var drainValues = [0.0, null, 0.015, 0.035, 0.065, 0.12];
var drainColors = [0xFF39FF14, 0xFF00F0FF, 0xFFFFD700, 0xFFFF9E00, 0xFFFF5533, 0xFFFF2A4B];
var drainIndex = 1;

var minHpLabels = ["Aus (0.0)", "0.1", "0.5", "1.0", "1.5", "2.0"];
var minHpValues = [0.0, 0.1, 0.5, 1.0, 1.5, 2.0];
var minHpColors = [0xFF00F0FF, 0xFFFFD700, 0xFF39FF14, 0xFF39FF14, 0xFF39FF14, 0xFF39FF14];
var minHpIndex = 0;

var autoHealLabels = ["Aus", "Langsam (0.03)", "Normal (0.05)", "Schnell (0.08)"];
var autoHealValues = [0.0, 0.03, 0.05, 0.08];
var autoHealColors = [0xFF00F0FF, 0xFFFFD700, 0xFF39FF14, 0xFF39FF14];
var autoHealIndex = 0;

var charSizeValues = [1.0, 0.5, 1.4];
var charSizeLabels = ["Normal", "Mini 0.5x", "Riese 1.4x"];
var charSizeIndex = 0;
var origBfScaleX = 1.0;
var origBfScaleY = 1.0;
var origBfHeight = 400.0;
var origDadScaleX = 1.0;
var origDadScaleY = 1.0;
var origDadHeight = 400.0;
var appliedBfOffsetY = 0.0;
var appliedDadOffsetY = 0.0;

var themes = [
    { name: "Neon-Cyan", primary: 0xFF00F0FF, secondary: 0xFF9D4EDD, lineR: 0xFFB026FF, tabBg: 0xFF1F355E, selBg: 0xFF1B2A4A },
    { name: "Blut-Rot",  primary: 0xFFFF2A4B, secondary: 0xFF990F2B, lineR: 0xFFFF6B35, tabBg: 0xFF4A1421, selBg: 0xFF3D101B },
    { name: "Gift-Grün", primary: 0xFF39FF14, secondary: 0xFF00A859, lineR: 0xFF00F5D4, tabBg: 0xFF123D22, selBg: 0xFF0F331C },
    { name: "Gold",      primary: 0xFFFFD700, secondary: 0xFFD97706, lineR: 0xFFFF9E00, tabBg: 0xFF45330D, selBg: 0xFF38290A }
];
var themeIndex = 0;

var hitsoundLabels = ["Aus", "Klick", "Bestätigen"];
var hitsoundIndex = 0;

var presetLabels = ["Keine", "Chill & Score", "Hardcore Boss", "Chaos Modchart"];
var presetIndex = 0;

var camZoomLabels = ["Standard", "Weit 0.55x", "Sehr Weit 0.4x", "Nah 1.25x"];
var camZoomValues = [null, 0.55, 0.4, 1.25];
var camZoomPresetIndex = 0;
var origDefaultCamZoom = 1.0;

var comboBoostLabels = ["Aus", "+100 Combo", "+500 Combo", "+999 Combo"];
var comboBoostValues = [0, 100, 500, 999];
var comboBoostIndex = 0;

// Dauerhaft gespeicherte [AN/AUS]-Schalter
var cheats = {
    godMode: false, botplay: false, scoreBot: false, alwaysSick: false, fcChallenge: false,
    randomizer: false, stealthNotes: false, hideOppStrums: false, mirrorMode: false,
    waveStrums: false, tornadoStrums: false, bassShake: false, middleScroll: false,
    dodgeBoss: false, lifeSteal: false, partyStrobe: false,
    rainbowArrows: false, liveStats: false, lockCam: false, hideHud: false,
    hypnoPendulum: false, inkSabotage: false, indieBlade: false, iceFreeze: false,
    liveScrollFlip: false, camTilt: false, headstand180: false, playOpponent: false,
    msOffsetDisplay: false
};

// Pausen- & Laufzeitvariablen
var savedCanPause = true;
var savedCanAccessDebug = true;
var savedGeneratedMusic = true;
var savedStartedCountdown = true;
var pausedDuringCountdown = false;
var pausedSongPos = 0.0;
var savedMouseVisible = false;
var savedCamZooming = true;
var lockedCamZoom = 1.0;

var oppHealthBefore = null;
var oppDrainProtected = false;
var bassShakeIntensity = 0.0;
var pgjpSpecialAnim = false;

// Randomizer-Laufzeitdaten
var lastRandTime = -999999.0;
var usedRandLanes = [false, false, false, false];
var noteColNames = ["purple", "blue", "green", "red"];
var randNoteRefs = [];
var randOrigDirs = [];
var randNewDirs = [];

// Boss-Mechaniken
var dodgeActive = false;
var dodgeTimer = 0.0;
var hypnoCyclePrompted = false;
var hypnoPressedInCycle = false;
var hypnoVeilAlpha = 0.0;
var indieActive = false;
var indieTimer = 0.0;
var iceActive = false;
var frozenLane = 0;
var iceHitsLeft = 0;
var laneLabelsDE = ["LINKS", "RUNTER", "HOCH", "RECHTS"];

var origDownScroll = false;
var flippedDownScroll = false;
var lastPlayOpponentState = false;

var strobeColors = [0xFF00F0FF, 0xFFFF2E93, 0xFF39FF14, 0xFFFFD700, 0xFFB026FF];
var strobeIndex = 0;
var rainbowPalette = [];
var rainbowTimer = 0.0;
var fpsFrames = 0;
var fpsTimer = 0.0;
var currentFps = 60;

// Originale StrumLine-, HUD- & Dirty-Flags
var origStrumCpu = [];
var origStrumX = [];
var origStrumY = [];
var origStrumAlpha = [];
var strumPosDirty = false;
var oppHiddenDirty = false;
var stealthDirty = false;
var rainbowDirty = false;
var scrollFlipDirty = false;

var origHudVis = {
    healthBarBG: true,
    healthBar: true,
    iconP1: true,
    iconP2: true,
    scoreTxt: true,
    missesTxt: true,
    accuracyTxt: true
};

// Timer-Referenzen
var tmrRestorePause = null;
var tmrResetLabel = null;
var tmrPresetLabel = null;
var tmrChaosLabel = null;
var tmrSkipFwdLabel = null;
var tmrSkipBackLabel = null;
var tmrHideDodge = null;
var tmrHideIndie = null;
var mousePt = null;

// ============================================================================
//  8 Klassen / Tabs (Navigation via Q / E oder Mausklick)
// ============================================================================
var tabs = [
    { title: "GAMEPLAY", items: [
        { id: "godMode",     label: "Gott-Modus",                  kind: "toggle" },
        { id: "botplay",     label: "Normales Botplay",            kind: "toggle" },
        { id: "scoreBot",    label: "Auto-Copilot (+ Score)",      kind: "toggle" },
        { id: "botAcc",      label: "Auto-Copilot Genauigkeit",    kind: "choice" },
        { id: "alwaysSick",  label: "Immer \"Sick!\" treffen",     kind: "toggle" },
        { id: "fcChallenge", label: "FC-Challenge (1 Miss = Tod)", kind: "toggle" },
        { id: "oppDrain",    label: "Gegner-Health-Drain",         kind: "choice" },
        { id: "minHp",       label: "Min HP Level",                kind: "choice" },
        { id: "autoHeal",    label: "Auto-Heal",                   kind: "choice" },
        { id: "restartNow",  label: "Song sofort neu starten",     kind: "action" }
    ]},
    { title: "PFEILE", items: [
        { id: "playback",      label: "Song-Geschwindigkeit",        kind: "choice" },
        { id: "arrowSpeed",    label: "Pfeil-Geschwindigkeit",       kind: "choice" },
        { id: "randomizer",    label: "Zufalls-Pfeile (Randomizer)", kind: "toggle" },
        { id: "stealthNotes",  label: "Geister-Noten (Stealth)",     kind: "toggle" },
        { id: "hideOppStrums", label: "Gegner-Pfeile ausblenden",    kind: "toggle" },
        { id: "mirrorMode",    label: "Spiegel-Modus (Mirror)",      kind: "toggle" }
    ]},
    { title: "MODCHARTS", items: [
        { id: "waveStrums",    label: "Tanzende Pfeile (Wave)",      kind: "toggle" },
        { id: "tornadoStrums", label: "Wirbelsturm-Pfeile (Tornado)",kind: "toggle" },
        { id: "bassShake",     label: "Erdbeben-Pfeile (Bass Shake)",kind: "toggle" },
        { id: "middleScroll",  label: "Middlescroll erzwingen",      kind: "toggle" }
    ]},
    { title: "KAMPF / FUN", items: [
        { id: "dodgeBoss",   label: "Boss-Ausweich-Angriff (SPACE)", kind: "toggle" },
        { id: "lifeSteal",   label: "Vampir-Heilung (Life Steal)",   kind: "toggle" },
        { id: "partyStrobe", label: "Party-Stroboskop (Beat Flash)", kind: "toggle" },
        { id: "charSize",    label: "Charakter-Größe",               kind: "choice" }
    ]},
    { title: "OPTIK", items: [
        { id: "quickPreset",   label: "Schnell-Presets",             kind: "choice" },
        { id: "menuTheme",     label: "Menü-Farbtheme",              kind: "choice" },
        { id: "hitsound",      label: "Tasten-Hitsound",             kind: "choice" },
        { id: "rainbowArrows", label: "Regenbogen-Pfeile",           kind: "toggle" },
        { id: "liveStats",     label: "Live-Stats HUD",              kind: "toggle" },
        { id: "lockCam",       label: "Kamera-Zoom / Shake sperren", kind: "toggle" },
        { id: "hideHud",       label: "HUD ausblenden",              kind: "toggle" },
        { id: "skip10",        label: "Song +10 Sek. vorspulen",     kind: "action" },
        { id: "rewind10",      label: "Song -10 Sek. zurückspulen",  kind: "action" },
        { id: "winSong",       label: "Song sofort gewinnen",        kind: "action" },
        { id: "resetAll",      label: "Alle Settings zurücksetzen",  kind: "action" }
    ]},
    { title: "BOSSES", items: [
        { id: "hypnoPendulum", label: "Hypno-Pendel (SPACE im Takt)",        kind: "toggle" },
        { id: "inkSabotage",   label: "Tinten-Sabotage (Impostor/Bendy)",    kind: "toggle" },
        { id: "indieBlade",    label: "Indie-Cross Klingen-Angriff (SHIFT)", kind: "toggle" },
        { id: "iceFreeze",     label: "Taste Vereisen (Mash to Break)",      kind: "toggle" }
    ]},
    { title: "CHAOS / CAM", items: [
        { id: "liveScrollFlip", label: "Live Scroll-Flip (Up/Down)",          kind: "toggle" },
        { id: "camTilt",        label: "Kamera-Schaukeln (Cam Tilt)",         kind: "toggle" },
        { id: "headstand180",   label: "180°-Kopfstand-Modus",                kind: "toggle" },
        { id: "playOpponent",   label: "Gegner-Seite spielen (Play Opponent)",kind: "toggle" }
    ]},
    { title: "SANDBOX", items: [
        { id: "msOffsetDisplay", label: "Millisekunden-Offset-Anzeige (ms)", kind: "toggle" },
        { id: "camZoomPreset",   label: "Kamera-Zoom-Regler",                kind: "choice" },
        { id: "comboBoost",      label: "Start-Combo Boost",                 kind: "choice" },
        { id: "multiModChaos",   label: "Multi-Mod Chaos-Preset",            kind: "action" }
    ]}
];

// UI-Element-Container
var uiElements = [];
var mmGlowOuter = null;
var mmBorderCyan = null;
var mmBg = null;
var mmHeaderBg = null;
var mmHeaderAccent = null;
var mmHeaderLineL = null;
var mmHeaderLineR = null;
var mmTabBg = [];
var mmTabLine = [];
var mmTabTxt = [];
var mmSelBg = null;
var mmSelBar = null;
var mmFooterLine = null;
var mmFooterBg = null;
var mmTitle = null;
var mmSubtitle = null;
var mmBadge = null;
var mmLabels = [];
var mmVals = [];
var mmFooterText = null;
var mmWatermark = null;

// Overlay-Sprites
var strobeFlash = null;
var hypnoVeil = null;
var inkSplats = [];
var hypnoAnchor = null;
var hypnoRod = null;
var hypnoRing = null;
var hypnoBob = null;
var hypnoHint = null;
var statsBorder = null;
var statsBg = null;
var statsTitle = null;
var statsTxt = null;
var msTxt = null;
var dodgeBorder = null;
var dodgeBg = null;
var dodgeBarBg = null;
var dodgeBar = null;
var dodgeTxt = null;
var dodgeSub = null;
var indieBorder = null;
var indieBg = null;
var indieBlade = null;
var indieBarBg = null;
var indieBar = null;
var indieTxt = null;
var indieSub = null;
var iceBox = null;
var iceTxt = null;
var iceBannerBg = null;
var iceBannerTxt = null;

// ============================================================================
//  Hilfsfunktionen
// ============================================================================
function buildRainbowPalette() {
    rainbowPalette = [];
    for (i in 0...36) {
        var h = (i / 36.0) * 6.0;
        var s = Std.int(h);
        var f = h - s;
        var r = 1.0;
        var g = 1.0;
        var b = 1.0;
        if (s == 0) { r = 1.0; g = f; b = 0.0; }
        else if (s == 1) { r = 1.0 - f; g = 1.0; b = 0.0; }
        else if (s == 2) { r = 0.0; g = 1.0; b = f; }
        else if (s == 3) { r = 0.0; g = 1.0 - f; b = 1.0; }
        else if (s == 4) { r = f; g = 0.0; b = 1.0; }
        else { r = 1.0; g = 0.0; b = 1.0 - f; }
        var ri = Std.int(r * 255);
        var gi = Std.int(g * 255);
        var bi = Std.int(b * 255);
        rainbowPalette.push(0xFF000000 | (ri << 16) | (gi << 8) | bi);
    }
}

function format2Dec(v) {
    var neg = v < 0;
    var av = Math.abs(v);
    var whole = Std.int(av);
    var frac = Math.round((av - whole) * 100);
    if (frac >= 100) { whole += 1; frac -= 100; }
    return (neg ? "-" : "") + whole + "." + (frac < 10 ? "0" + frac : "" + frac);
}

function pad2(n) {
    return n < 10 ? "0" + n : "" + n;
}

function clampIdx(v, defVal, maxLen) {
    if (v == null) return defVal;
    var iv = Std.int(v);
    if (iv < 0 || iv >= maxLen) return defVal;
    return iv;
}

function savePersistentSettings() {
    var dataObj = FlxG.save.data.pgjpModMenu;
    if (dataObj == null) dataObj = {};
    for (k in Reflect.fields(cheats)) {
        Reflect.setField(dataObj, k, Reflect.field(cheats, k) == true);
    }
    dataObj.botAccIndex = botAccIndex;
    dataObj.drainIndex = drainIndex;
    dataObj.minHpIndex = minHpIndex;
    dataObj.autoHealIndex = autoHealIndex;
    dataObj.charSizeIndex = charSizeIndex;
    dataObj.themeIndex = themeIndex;
    dataObj.hitsoundIndex = hitsoundIndex;
    dataObj.presetIndex = presetIndex;
    dataObj.camZoomPresetIndex = camZoomPresetIndex;
    dataObj.comboBoostIndex = comboBoostIndex;
    FlxG.save.data.pgjpModMenu = dataObj;
    FlxG.save.flush();
}

function loadPersistentSettings() {
    var dataObj = FlxG.save.data.pgjpModMenu;
    if (dataObj == null) return;
    for (k in Reflect.fields(cheats)) {
        Reflect.setField(cheats, k, Reflect.field(dataObj, k) == true);
    }
    botAccIndex        = clampIdx(dataObj.botAccIndex, 0, botAccLabels.length);
    drainIndex         = clampIdx(dataObj.drainIndex, 1, drainLabels.length);
    minHpIndex         = clampIdx(dataObj.minHpIndex, 0, minHpValues.length);
    autoHealIndex      = clampIdx(dataObj.autoHealIndex, 0, autoHealValues.length);
    charSizeIndex      = clampIdx(dataObj.charSizeIndex, 0, charSizeValues.length);
    themeIndex         = clampIdx(dataObj.themeIndex, 0, themes.length);
    hitsoundIndex      = clampIdx(dataObj.hitsoundIndex, 0, hitsoundLabels.length);
    presetIndex        = clampIdx(dataObj.presetIndex, 0, presetLabels.length);
    camZoomPresetIndex = clampIdx(dataObj.camZoomPresetIndex, 0, camZoomLabels.length);
    comboBoostIndex    = clampIdx(dataObj.comboBoostIndex, 0, comboBoostValues.length);
    if (cheats.scoreBot && cheats.botplay) cheats.botplay = false;
}

function playSfx(typeId, vol) {
    CoolUtil.playMenuSFX(typeId, vol);
}

function getMusicLengthMs() {
    if (inst != null && inst.length > 0) return inst.length;
    if (FlxG.sound.music != null && FlxG.sound.music.length > 0) return FlxG.sound.music.length;
    return 0.0;
}

function getHumanStrumLineIndex() {
    if (strumLines == null || strumLines.members == null) return -1;
    if (cheats.playOpponent) {
        if (strumLines.members.length > 0 && strumLines.members[0] != null) return 0;
    }
    for (i in 0...strumLines.members.length) {
        var sl = strumLines.members[i];
        if (sl != null && !sl.opponentSide) return i;
    }
    return strumLines.members.length > 1 ? 1 : 0;
}

function isHumanStrumLine(sl) {
    if (sl == null) return false;
    var hIdx = getHumanStrumLineIndex();
    if (hIdx < 0 || strumLines == null) return false;
    return sl == strumLines.members[hIdx];
}

function getHumanStrum(lane) {
    var hIdx = getHumanStrumLineIndex();
    if (hIdx < 0 || strumLines == null || strumLines.members[hIdx] == null) return null;
    var members = strumLines.members[hIdx].members;
    if (members == null || lane < 0 || lane >= members.length) return null;
    return members[lane];
}

function enforceMinHp() {
    var minHp = minHpValues[minHpIndex];
    if (minHp > 0.0 && !cheats.godMode) {
        if (health < minHp) health = minHp;
    }
}

function captureOriginalStrums(onlyIfUnmodified) {
    if (strumLines == null || strumLines.members == null) return;
    if (onlyIfUnmodified && (strumPosDirty || oppHiddenDirty)) return;

    origStrumCpu = [];
    origStrumX = [];
    origStrumY = [];
    origStrumAlpha = [];

    for (i in 0...strumLines.members.length) {
        var sl = strumLines.members[i];
        origStrumCpu.push(sl != null ? sl.cpu : true);
        var sx = [];
        var sy = [];
        var sa = [];
        var restY = (sl != null && sl.startingPos != null) ? sl.startingPos.y : 50.0;
        if (sl != null && sl.members != null) {
            for (st in sl.members) {
                sx.push(st != null ? st.x : 0.0);
                // Waehrend des Intro-Tweens steht st.y oft kurz auf startingPos.y - 10 und st.alpha auf 0!
                var yVal = restY;
                if (st != null) {
                    if (sl.startingPos != null && Math.abs((st.y + 10.0) - sl.startingPos.y) <= 1.5 && st.alpha <= 0.05) {
                        yVal = sl.startingPos.y;
                    } else {
                        yVal = st.y;
                    }
                }
                sy.push(yVal);
                // Niemals 0.0 vom Intro-Fade-In als Standard-Alpha speichern!
                var aVal = (st != null && st.alpha > 0.05) ? st.alpha : 1.0;
                sa.push(aVal);
            }
        }
        origStrumX.push(sx);
        origStrumY.push(sy);
        origStrumAlpha.push(sa);
    }
}

// ============================================================================
//  Weekend-1 / Blazin' Animations-Mapping (Auto-Copilot)
// ============================================================================
function bfHasAnim(animName) {
    if (boyfriend == null) return false;
    return boyfriend.hasAnimation(animName);
}

function getWeekend1CombatAnim(noteType) {
    if (noteType == null || noteType == "") return null;
    if (noteType == "weekend-1-blockhigh" || noteType == "weekend-1-blocklow" || noteType == "weekend-1-block") return "block";
    if (noteType == "weekend-1-dodgelow" || noteType == "weekend-1-dodgehigh" || noteType == "weekend-1-dodge") return "dodge";
    if (noteType == "weekend-1-punchhigh" || noteType == "weekend-1-punchhighblocked" || noteType == "weekend-1-punchhighdodged") {
        return FlxG.random.bool(50) ? "punchHigh1" : "punchHigh2";
    }
    if (noteType == "weekend-1-punchlow" || noteType == "weekend-1-punchlowdodged" || noteType == "weekend-1-punchlowblocked") {
        return FlxG.random.bool(50) ? "punchLow1" : "punchLow2";
    }
    if (noteType == "weekend-1-hithigh") return "hitHigh";
    if (noteType == "weekend-1-hitlow") return "hitLow";
    if (noteType == "weekend-1-blockspin" || noteType == "weekend-1-punchhighspin" || noteType == "weekend-1-punchlowspin") return "hitSpin";
    if (noteType == "weekend-1-fakeout") return "fakeout";
    if (noteType == "weekend-1-taunt" || noteType == "weekend-1-tauntforce" || noteType == "weekend-1-cantaunt") return "taunt";
    if (noteType == "weekend-1-picouppercutprep" || noteType == "weekend-1-darnelluppercutprep") return "uppercutPrep";
    if (noteType == "weekend-1-picouppercut" || noteType == "weekend-1-darnelluppercut") return "uppercut";
    if (noteType == "weekend-1-idle") return "idle";
    return null;
}

function resolveWeekend1Anim(targetAnim) {
    if (bfHasAnim(targetAnim)) return targetAnim;
    if (targetAnim == "punchHigh2" && bfHasAnim("punchHigh1")) return "punchHigh1";
    if (targetAnim == "punchHigh1" && bfHasAnim("punchHigh2")) return "punchHigh2";
    if (targetAnim == "punchLow2" && bfHasAnim("punchLow1")) return "punchLow1";
    if (targetAnim == "punchLow1" && bfHasAnim("punchLow2")) return "punchLow2";
    if (targetAnim == "hitSpin") {
        if (bfHasAnim("blockSpin")) return "blockSpin";
        if (bfHasAnim("blockspin")) return "blockspin";
        if (bfHasAnim("block")) return "block";
    }
    if ((targetAnim == "hitHigh" || targetAnim == "hitLow") && bfHasAnim("hit")) return "hit";
    if (targetAnim == "idle" && bfHasAnim("danceLeft")) return "danceLeft";
    return null;
}

// ============================================================================
//  Audio- & Pausen-Synchronisation (Echte Pause)
// ============================================================================
function applyPlaybackRate() {
    var rate = playbackRates[playbackIndex];
    try {
        if (FlxG.sound.music != null) FlxG.sound.music.pitch = rate;
        if (inst != null) inst.pitch = rate;
        if (vocals != null) vocals.pitch = rate;
        if (strumLines != null && strumLines.members != null) {
            for (sl in strumLines.members) {
                if (sl != null && sl.vocals != null) sl.vocals.pitch = rate;
            }
        }
    } catch (e:Dynamic) {}
}

function setCharactersActive(isActive) {
    if (boyfriend != null) boyfriend.active = isActive;
    if (dad != null) dad.active = isActive;
    if (gf != null) gf.active = isActive;
    if (strumLines != null && strumLines.members != null) {
        for (sl in strumLines.members) {
            if (sl != null && sl.characters != null) {
                for (c in sl.characters) {
                    if (c != null) c.active = isActive;
                }
            }
        }
    }
}

function pauseAudioTracks() {
    if (FlxG.sound.music != null) FlxG.sound.music.pause();
    if (inst != null) inst.pause();
    if (vocals != null) vocals.pause();
    if (strumLines != null && strumLines.members != null) {
        for (sl in strumLines.members) {
            if (sl != null && sl.vocals != null) sl.vocals.pause();
        }
    }
}

function resumeAudioTracksSynced(targetPos) {
    var safePos = Math.max(0.0, targetPos);
    Conductor.songPosition = safePos;
    try {
        resyncVocals();
    } catch (e:Dynamic) {
        if (inst != null) {
            inst.time = safePos;
            inst.resume();
        } else if (FlxG.sound.music != null) {
            FlxG.sound.music.time = safePos;
            FlxG.sound.music.resume();
        }
        if (vocals != null && vocals.length > 0 && safePos <= vocals.length) {
            vocals.time = safePos;
            vocals.resume();
        }
        if (strumLines != null && strumLines.members != null) {
            for (sl in strumLines.members) {
                if (sl != null && sl.vocals != null && sl.vocals.length > 0 && safePos <= sl.vocals.length) {
                    sl.vocals.time = safePos;
                    sl.vocals.resume();
                }
            }
        }
    }
    if (playbackModified) applyPlaybackRate();
}

// ============================================================================
//  Boss- & Effekt-Overlays
// ============================================================================
function setHypnoVisible(vis) {
    hypnoVeil.visible = vis;
    hypnoAnchor.visible = vis;
    hypnoRod.visible = vis;
    hypnoRing.visible = vis;
    hypnoBob.visible = vis;
    hypnoHint.visible = vis;
    if (!vis) {
        hypnoCyclePrompted = false;
        hypnoPressedInCycle = false;
        hypnoVeilAlpha = 0.0;
        hypnoVeil.alpha = 0.0;
    } else {
        hypnoHint.text = "PENDEL: DRÜCKE [SPACE] ALLE 4 BEATS!";
        hypnoHint.color = 0xFFE9D5FF;
    }
}

function hideInkSplatters() {
    for (spr in inkSplats) {
        FlxTween.cancelTweensOf(spr);
        spr.alpha = 0.0;
        spr.visible = false;
    }
}

function triggerInkSabotage() {
    var inkY = flippedDownScroll ? [520, 565, 540, 580, 530] : [25, 65, 40, 75, 35];
    var inkX = [390, 520, 650, 770, 880];
    for (k in 0...5) {
        var spr = inkSplats[k];
        FlxTween.cancelTweensOf(spr);
        spr.x = inkX[k] + FlxG.random.int(-20, 20);
        spr.y = inkY[k] + FlxG.random.int(-15, 15);
        spr.angle = FlxG.random.int(-25, 25);
        spr.alpha = 0.92;
        spr.visible = true;
        FlxTween.tween(spr, { alpha: 0.0 }, 2.5, {
            ease: FlxEase.quadIn,
            onComplete: function(_) {
                if (spr.alpha <= 0.01) spr.visible = false;
            }
        });
    }
    playSfx(2, 0.45);
}

function setDodgeVisible(vis) {
    dodgeBorder.visible = vis;
    dodgeBg.visible = vis;
    dodgeBarBg.visible = vis;
    dodgeBar.visible = vis;
    dodgeTxt.visible = vis;
    dodgeSub.visible = vis;
}

function hideDodgeWarning() {
    dodgeActive = false;
    dodgeTimer = 0.0;
    setDodgeVisible(false);
}

function showDodgeWarning() {
    dodgeActive = true;
    dodgeTimer = 0.80;
    dodgeBorder.color = 0xFFFF1E38;
    dodgeBar.color = 0xFFFF2A4B;
    dodgeBar.scale.x = 1.0;
    dodgeTxt.text = "[ ! ] ACHTUNG: DRÜCKE [SPACE] ! [ ! ]";
    dodgeTxt.color = 0xFFFFFFFF;
    dodgeSub.text = "BOSS-ANGRIFF! RECHTZEITIG AUSWEICHEN!";
    dodgeSub.color = 0xFFFF99AA;
    setDodgeVisible(true);
    playSfx(2, 0.65);
}

function setIndieVisible(vis) {
    indieBorder.visible = vis;
    indieBg.visible = vis;
    indieBlade.visible = vis;
    indieBarBg.visible = vis;
    indieBar.visible = vis;
    indieTxt.visible = vis;
    indieSub.visible = vis;
}

function hideIndieWarning() {
    indieActive = false;
    indieTimer = 0.0;
    setIndieVisible(false);
}

function showIndieWarning() {
    indieActive = true;
    indieTimer = 0.85;
    indieBorder.color = 0xFFFF8C00;
    indieBar.color = 0xFFFFA500;
    indieBar.scale.x = 1.0;
    indieTxt.text = "KLINGEN-ANGRIFF!";
    indieTxt.color = 0xFFFFD700;
    indieSub.text = "DRÜCKE [SHIFT] ODER [SPACE]!";
    indieSub.color = 0xFFFFFFFF;
    setIndieVisible(true);
    playSfx(0, 0.70);
}

function unfreezeIce() {
    iceActive = false;
    iceHitsLeft = 0;
    iceBox.visible = false;
    iceTxt.visible = false;
    iceBannerBg.visible = false;
    iceBannerTxt.visible = false;
    var st = getHumanStrum(frozenLane);
    if (st != null && !cheats.rainbowArrows) st.color = 0xFFFFFFFF;
}

function triggerIceFreeze() {
    var hIdx = getHumanStrumLineIndex();
    var kc = (hIdx >= 0 && strumLines.members[hIdx].members != null) ? strumLines.members[hIdx].members.length : 4;
    if (kc <= 0) kc = 4;
    frozenLane = FlxG.random.int(0, kc - 1);
    iceActive = true;
    iceHitsLeft = 4;
    iceBox.visible = true;
    iceTxt.visible = true;
    iceBannerBg.visible = true;
    iceBannerTxt.visible = true;
    iceTxt.text = "4x";
    var lName = frozenLane < laneLabelsDE.length ? laneLabelsDE[frozenLane] : ("TASTE " + (frozenLane + 1));
    iceBannerTxt.text = "TASTE [" + lName + "] VEREIST! (4x HÄMMERN!)";
    playSfx(2, 0.55);
}

// ============================================================================
//  Live-Effekte & Visuals anwenden
// ============================================================================
function applyMenuTheme() {
    var th = themes[themeIndex];
    mmGlowOuter.color = th.secondary;
    mmBorderCyan.color = th.primary;
    mmHeaderAccent.color = th.primary;
    mmHeaderLineL.color = th.primary;
    mmHeaderLineR.color = th.lineR;
    mmSelBg.color = th.selBg;
    mmSelBar.color = th.primary;
    mmTitle.color = th.primary;
    mmSubtitle.color = th.lineR;
    mmWatermark.color = th.primary;
    statsBorder.color = th.primary;
    statsTitle.color = th.primary;
}

function applyHudVisibility() {
    var show = !cheats.hideHud;
    if (healthBarBG != null) healthBarBG.visible = show && origHudVis.healthBarBG;
    if (healthBar != null) healthBar.visible = show && origHudVis.healthBar;
    if (iconP1 != null) iconP1.visible = show && origHudVis.iconP1;
    if (iconP2 != null) iconP2.visible = show && origHudVis.iconP2;
    if (scoreTxt != null) scoreTxt.visible = show && origHudVis.scoreTxt;
    if (missesTxt != null) missesTxt.visible = show && origHudVis.missesTxt;
    if (accuracyTxt != null) accuracyTxt.visible = show && origHudVis.accuracyTxt;
    if (iconArray != null) {
        for (ic in iconArray) {
            if (ic != null) ic.visible = show;
        }
    }
}

function applyLiveStatsVisibility() {
    var v = cheats.liveStats;
    statsBorder.visible = v;
    statsBg.visible = v;
    statsTitle.visible = v;
    statsTxt.visible = v;
}

function applyCharacterSize() {
    var mult = charSizeValues[charSizeIndex];
    if (boyfriend != null) {
        boyfriend.scale.set(origBfScaleX * mult, origBfScaleY * mult);
        var off = (origBfHeight * 0.5) * (1.0 - mult);
        boyfriend.y = (boyfriend.y - appliedBfOffsetY) + off;
        appliedBfOffsetY = off;
    }
    if (dad != null) {
        dad.scale.set(origDadScaleX * mult, origDadScaleY * mult);
        var offD = (origDadHeight * 0.5) * (1.0 - mult);
        dad.y = (dad.y - appliedDadOffsetY) + offD;
        appliedDadOffsetY = offD;
    }
}

function applyCamZoomPreset() {
    var z = camZoomValues[camZoomPresetIndex];
    if (z == null) z = origDefaultCamZoom;
    defaultCamZoom = z;
    if (cheats.lockCam) {
        lockedCamZoom = z;
        if (camGame != null) camGame.zoom = z;
    } else if (menuOpen) {
        if (camGame != null) camGame.zoom = z;
    }
}

function getBaseStrumX(slIdx, d) {
    var members = strumLines.members[slIdx].members;
    var kc = members != null ? members.length : 4;
    var col = cheats.mirrorMode ? ((kc - 1) - d) : d;
    var hIdx = getHumanStrumLineIndex();

    if (slIdx == hIdx) {
        if (cheats.middleScroll) {
            var startX = (FlxG.width * 0.5) - ((kc * 112) * 0.5);
            return startX + (col * 112);
        }
        if (cheats.playOpponent) {
            var pIdx = strumLines.members.length > 1 ? 1 : 0;
            if (origStrumX[pIdx] != null && col < origStrumX[pIdx].length) return origStrumX[pIdx][col];
            return 732 + (col * 112);
        }
        if (origStrumX[slIdx] != null && col < origStrumX[slIdx].length) return origStrumX[slIdx][col];
        return 732 + (col * 112);
    } else {
        if (cheats.playOpponent && slIdx == 1) {
            if (origStrumX[0] != null && col < origStrumX[0].length) return origStrumX[0][col];
            return 92 + (col * 112);
        }
        if (origStrumX[slIdx] != null && col < origStrumX[slIdx].length) return origStrumX[slIdx][col];
        return 92 + (col * 112);
    }
}

function syncCpuAndControlsState() {
    if (strumLines == null || strumLines.members == null) return;
    var hIdx = getHumanStrumLineIndex();
    for (i in 0...strumLines.members.length) {
        var sl = strumLines.members[i];
        if (sl == null) continue;
        if (cheats.botplay) {
            sl.cpu = true;
        } else if (i == hIdx) {
            sl.cpu = false;
            if (sl.controls == null) sl.controls = controls;
        } else if (cheats.playOpponent) {
            sl.cpu = true;
        } else {
            sl.cpu = origStrumCpu[i];
        }
    }
    if (cheats.botplay) validScore = false;
}

function getOrComputeRandDir(n, sl, kc) {
    var idx = randNoteRefs.indexOf(n);
    if (idx >= 0) {
        return { orig: randOrigDirs[idx], rand: randNewDirs[idx] };
    }
    var origDir = n.noteData % kc;
    var newDir = origDir;
    if (n.isSustainNote && n.prevNote != null) {
        var pIdx = randNoteRefs.indexOf(n.prevNote);
        newDir = (pIdx >= 0) ? randNewDirs[pIdx] : (n.prevNote.noteData % kc);
    } else {
        if (Math.abs(n.strumTime - lastRandTime) >= 5.0) {
            lastRandTime = n.strumTime;
            usedRandLanes = [];
            for (k in 0...kc) usedRandLanes.push(false);
        }
        var pool = [];
        for (d in 0...kc) {
            if (!usedRandLanes[d]) pool.push(d);
        }
        if (pool.length == 0) {
            for (d in 0...kc) pool.push(d);
        }
        newDir = pool[FlxG.random.int(0, pool.length - 1)];
        usedRandLanes[newDir] = true;
    }
    randNoteRefs.push(n);
    randOrigDirs.push(origDir);
    randNewDirs.push(newDir);
    return { orig: origDir, rand: newDir };
}

function rebindNoteColorAnim(n, dir) {
    if (n == null || n.frames == null || n.animation == null) return;
    var colName = noteColNames[dir % 4];
    try {
        var hasStd = false;
        for (f in n.frames.frames) {
            if (f != null && f.name != null && StringTools.startsWith(f.name, colName + "0")) {
                hasStd = true;
                break;
            }
        }
        if (!hasStd) return;
        var curName = (n.animation.curAnim != null) ? n.animation.curAnim.name : (n.isSustainNote ? "hold" : "scroll");
        n.animation.addByPrefix("scroll", colName + "0", 24, true);
        n.animation.addByPrefix("hold", colName + " hold piece", 24, true);
        n.animation.addByPrefix("holdend", colName + " hold end", 24, true);
        if (n.animation.exists(curName)) n.animation.play(curName, true);
    } catch (e:Dynamic) {}
}

function applyRandomizerState() {
    if (strumLines == null || strumLines.members == null) return;
    for (sl in strumLines.members) {
        if (sl == null || sl.notes == null) continue;
        var human = isHumanStrumLine(sl);
        var kc = (sl.members != null && sl.members.length > 0) ? sl.members.length : 4;
        for (n in sl.notes.members) {
            if (n == null || n.wasGoodHit || n.avoid) continue;
            var info = getOrComputeRandDir(n, sl, kc);
            var targetDir = (cheats.randomizer && human) ? info.rand : info.orig;
            if ((n.noteData % kc) != targetDir) {
                n.noteData = targetDir;
                rebindNoteColorAnim(n, targetDir);
            }
        }
    }
}

function applyStrumStates() {
    if (strumLines == null || strumLines.members == null) return;

    var posModActive = cheats.mirrorMode || cheats.middleScroll || cheats.playOpponent || cheats.waveStrums || cheats.tornadoStrums || cheats.bassShake;
    var hideOppActive = cheats.middleScroll || cheats.hideOppStrums;
    var stealthActive = cheats.stealthNotes;
    var rainbowActive = cheats.rainbowArrows;

    var touchPos = posModActive || strumPosDirty;
    var touchHide = hideOppActive || oppHiddenDirty;
    var touchStealth = stealthActive || stealthDirty;
    var touchRainbow = rainbowActive || rainbowDirty;

    // Solange keine Pfeil-Option aktiv ist (und auch keine zuvor aktiv war), Strums nicht anfassen!
    if (!touchPos && !touchHide && !touchStealth && !touchRainbow) return;

    var hIdx = getHumanStrumLineIndex();
    for (slIdx in 0...strumLines.members.length) {
        var sl = strumLines.members[slIdx];
        if (sl == null) continue;
        var isHuman = (slIdx == hIdx);
        var hideThisSl = (!isHuman) && hideOppActive;

        if (sl.members != null) {
            for (d in 0...sl.members.length) {
                var st = sl.members[d];
                if (st == null) continue;

                if (touchPos) {
                    st.x = getBaseStrumX(slIdx, d);
                    if (origStrumY[slIdx] != null && d < origStrumY[slIdx].length) {
                        st.y = origStrumY[slIdx][d];
                    }
                }

                if (touchHide) {
                    if (hideThisSl) {
                        st.alpha = 0.0;
                    } else if (origStrumAlpha[slIdx] != null && d < origStrumAlpha[slIdx].length) {
                        st.alpha = origStrumAlpha[slIdx][d];
                    } else {
                        st.alpha = 1.0;
                    }
                }

                if (touchRainbow && !rainbowActive && !(isHuman && iceActive && d == frozenLane)) {
                    st.color = 0xFFFFFFFF;
                }
            }
        }

        if (sl.notes != null) {
            for (n in sl.notes.members) {
                if (n == null) continue;
                if (touchHide) {
                    n.visible = !hideThisSl;
                }
                if (touchStealth && isHuman && !stealthActive) {
                    n.alpha = n.isSustainNote ? 0.6 : 1.0;
                }
                if (touchRainbow && !rainbowActive) {
                    n.color = 0xFFFFFFFF;
                }
            }
        }
    }

    strumPosDirty = posModActive;
    oppHiddenDirty = hideOppActive;
    stealthDirty = stealthActive;
    rainbowDirty = rainbowActive;
}

function applyAllVisualStates() {
    syncCpuAndControlsState();

    if (cheats.godMode) {
        health = maxHealth;
    } else {
        enforceMinHp();
    }

    if (!cheats.dodgeBoss) hideDodgeWarning();
    if (!cheats.indieBlade) hideIndieWarning();
    if (!cheats.iceFreeze) unfreezeIce();
    if (!cheats.inkSabotage) hideInkSplatters();
    setHypnoVisible(cheats.hypnoPendulum);

    if (!cheats.partyStrobe && strobeFlash != null) {
        FlxTween.cancelTweensOf(strobeFlash);
        strobeFlash.alpha = 0.0;
        strobeFlash.visible = false;
    }
    if (!cheats.msOffsetDisplay && msTxt != null) {
        FlxTween.cancelTweensOf(msTxt);
        msTxt.visible = false;
    }
    if (cheats.liveScrollFlip) {
        scrollFlipDirty = true;
    } else if (scrollFlipDirty) {
        flippedDownScroll = origDownScroll;
        downscroll = origDownScroll;
        scrollFlipDirty = false;
    }
    if (!cheats.camTilt) {
        if (camGame != null) camGame.angle = 0.0;
        if (camHUD != null) camHUD.angle = cheats.headstand180 ? 180.0 : 0.0;
    }

    applyCamZoomPreset();
    if (cheats.lockCam) {
        lockedCamZoom = defaultCamZoom;
        camZooming = false;
        if (camGame != null) {
            camGame.zoom = lockedCamZoom;
            camGame.shake(0, 0);
        }
        if (camHUD != null) {
            camHUD.zoom = 1.0;
            camHUD.shake(0, 0);
        }
    } else {
        camZooming = savedCamZooming || !startingSong;
    }

    if (cheats.playOpponent != lastPlayOpponentState) {
        lastPlayOpponentState = cheats.playOpponent;
    }
    applyRandomizerState();
    applyHudVisibility();
    applyLiveStatsVisibility();
    applyCharacterSize();
    applyStrumStates();
    applyMenuTheme();
}

function applyQuickPreset(idx) {
    for (k in Reflect.fields(cheats)) Reflect.setField(cheats, k, false);
    botAccIndex = 0;
    drainIndex = 1;
    minHpIndex = 0;
    autoHealIndex = 0;
    charSizeIndex = 0;
    themeIndex = 0;
    camZoomPresetIndex = 0;
    bassShakeIntensity = 0.0;
    oppHealthBefore = null;
    oppDrainProtected = false;

    if (idx == 1) {
        // Chill & Score
        cheats.godMode = true;
        cheats.scoreBot = true;
        cheats.alwaysSick = true;
        cheats.lifeSteal = true;
        cheats.middleScroll = true;
        cheats.rainbowArrows = true;
        cheats.liveStats = true;
        drainIndex = 0;
    } else if (idx == 2) {
        // Hardcore Boss
        drainIndex = 4;
        charSizeIndex = 2;
        themeIndex = 1;
        cheats.dodgeBoss = true;
        cheats.indieBlade = true;
        cheats.bassShake = true;
        cheats.liveStats = true;
    } else if (idx == 3) {
        // Chaos Modchart
        cheats.godMode = true;
        cheats.randomizer = true;
        cheats.waveStrums = true;
        cheats.tornadoStrums = true;
        cheats.bassShake = true;
        cheats.partyStrobe = true;
        cheats.rainbowArrows = true;
        cheats.liveStats = true;
        charSizeIndex = 1;
        themeIndex = 2;
    }
    applyAllVisualStates();
    savePersistentSettings();
}

function triggerMultiModChaosPreset() {
    cheats.hypnoPendulum = true;
    cheats.inkSabotage = true;
    cheats.camTilt = true;
    cheats.rainbowArrows = true;
    hypnoCyclePrompted = false;
    hypnoPressedInCycle = false;
    hypnoVeilAlpha = 0.0;
    applyAllVisualStates();
    savePersistentSettings();
}

function showMsOffsetPopup(diffMs) {
    if (!cheats.msOffsetDisplay) return;
    FlxTween.cancelTweensOf(msTxt);
    var txt = (diffMs >= 0) ? ("+" + diffMs + "ms") : (diffMs + "ms");
    var absD = Math.abs(diffMs);
    var col = (absD <= 25) ? 0xFF39FF14 : ((absD <= 60) ? 0xFF00F0FF : 0xFFFFD700);
    msTxt.text = txt;
    msTxt.color = col;
    msTxt.alpha = 1.0;
    msTxt.visible = true;
    FlxTween.tween(msTxt, { alpha: 0.0 }, 0.70, {
        ease: FlxEase.quadIn,
        onComplete: function(_) {
            if (msTxt.alpha <= 0.01) msTxt.visible = false;
        }
    });
}

function seekSongByOffset(deltaMs, isForward) {
    if (pausedDuringCountdown || startingSong) {
        playSfx(2, 0.45);
        if (isForward) {
            skipFwdFeedback = "[WARTE AUF GO!]";
            if (tmrSkipFwdLabel != null) tmrSkipFwdLabel.cancel();
            tmrSkipFwdLabel = new FlxTimer().start(0.9, function(_) {
                skipFwdFeedback = null;
                updateMenuDisplay();
            });
        } else {
            skipBackFeedback = "[WARTE AUF GO!]";
            if (tmrSkipBackLabel != null) tmrSkipBackLabel.cancel();
            tmrSkipBackLabel = new FlxTimer().start(0.9, function(_) {
                skipBackFeedback = null;
                updateMenuDisplay();
            });
        }
        return;
    }

    var curTime = Math.max(0.0, menuOpen ? pausedSongPos : Conductor.songPosition);
    var songLen = getMusicLengthMs();
    var targetTime = Math.max(0.0, curTime + deltaMs);
    if (songLen > 0 && targetTime >= songLen - 500) {
        targetTime = Math.max(curTime, songLen - 500);
    }

    oppHealthBefore = null;
    oppDrainProtected = false;
    if (dodgeActive) hideDodgeWarning();
    if (indieActive) hideIndieWarning();
    if (iceActive) unfreezeIce();

    if (strumLines != null && strumLines.members != null) {
        for (sl in strumLines.members) {
            if (sl == null || sl.notes == null) continue;
            if (isForward) {
                var toDel = [];
                for (n in sl.notes.members) {
                    if (n != null && n.strumTime < targetTime) toDel.push(n);
                }
                for (n in toDel) {
                    n.wasGoodHit = true;
                    sl.deleteNote(n);
                }
            } else {
                for (n in sl.notes.members) {
                    if (n != null && n.strumTime >= targetTime) n.tooLate = false;
                }
            }
        }
    }

    Conductor.songPosition = targetTime;
    if (menuOpen) {
        pausedSongPos = targetTime;
        if (FlxG.sound.music != null) FlxG.sound.music.time = targetTime;
        if (inst != null) inst.time = targetTime;
        if (vocals != null && vocals.length > 0 && targetTime <= vocals.length) vocals.time = targetTime;
        if (strumLines != null && strumLines.members != null) {
            for (sl in strumLines.members) {
                if (sl != null && sl.vocals != null && sl.vocals.length > 0 && targetTime <= sl.vocals.length) {
                    sl.vocals.time = targetTime;
                }
            }
        }
        pauseAudioTracks();
    } else {
        resumeAudioTracksSynced(targetTime);
    }

    playSfx(1, 0.50);
    if (isForward) {
        skipFwdFeedback = "[+10 SEK!]";
        if (tmrSkipFwdLabel != null) tmrSkipFwdLabel.cancel();
        tmrSkipFwdLabel = new FlxTimer().start(0.8, function(_) {
            skipFwdFeedback = null;
            updateMenuDisplay();
        });
    } else {
        skipBackFeedback = "[-10 SEK!]";
        if (tmrSkipBackLabel != null) tmrSkipBackLabel.cancel();
        tmrSkipBackLabel = new FlxTimer().start(0.8, function(_) {
            skipBackFeedback = null;
            updateMenuDisplay();
        });
    }
}

// ============================================================================
//  UI-Erstellungshelfer & Display-Update (alle auf menuCam!)
// ============================================================================
function makeOvSprite(x, y, w, h, color, alpha, vis) {
    var spr = new FlxSprite(x, y).makeGraphic(w, h, color);
    spr.scrollFactor.set(0, 0);
    spr.cameras = [menuCam];
    spr.alpha = alpha;
    spr.visible = vis;
    add(spr);
    return spr;
}

function makeOvText(txt, w, x, y, sz, col, bSz, bCol, align, vis) {
    var t = new FunkinText(x, y, w, txt, sz);
    t.color = col;
    t.borderSize = bSz;
    t.borderColor = bCol;
    t.alignment = align;
    t.scrollFactor.set(0, 0);
    t.cameras = [menuCam];
    t.visible = vis;
    add(t);
    return t;
}

function createMenuSprite(x, y, w, h, color, targetAlpha) {
    var spr = makeOvSprite(x, y, w, h, color, 0.0, false);
    spr.cameras = [menuCam];
    uiElements.push({ obj: spr, homeX: x, targetAlpha: targetAlpha });
    return spr;
}

function createMenuText(txt, w, x, y, sz, col, bSz, bCol, align, targetAlpha) {
    var t = makeOvText(txt, w, x, y, sz, col, bSz, bCol, align, false);
    t.cameras = [menuCam];
    t.alpha = 0.0;
    uiElements.push({ obj: t, homeX: x, targetAlpha: targetAlpha });
    return t;
}

function updateMenuDisplay() {
    if (!uiReady) return;
    var th = themes[themeIndex];

    for (t in 0...tabs.length) {
        if (t == activeTab) {
            mmTabBg[t].color = th.tabBg;
            mmTabLine[t].color = th.primary;
            mmTabTxt[t].color = 0xFFFFFFFF;
        } else if (t == hoveredTab) {
            mmTabBg[t].color = 0xFF18233B;
            mmTabLine[t].color = th.lineR;
            mmTabTxt[t].color = 0xFFD2E0FA;
        } else {
            mmTabBg[t].color = 0xFF0F1422;
            mmTabLine[t].color = 0xFF2B3960;
            mmTabTxt[t].color = 0xFF7F8EB2;
        }
    }

    var currentItems = tabs[activeTab].items;
    if (selectedIndex < 0) selectedIndex = 0;
    if (selectedIndex >= currentItems.length) selectedIndex = currentItems.length - 1;

    for (i in 0...maxRows) {
        var lbl = mmLabels[i];
        var val = mmVals[i];
        if (i < currentItems.length) {
            var item = currentItems[i];
            lbl.text = item.label;
            lbl.color = (i == selectedIndex) ? 0xFFFFFFFF : 0xFFB8C4DB;

            if (item.kind == "toggle") {
                var on = (Reflect.field(cheats, item.id) == true);
                val.text = on ? "[AN]" : "[AUS]";
                val.color = on ? 0xFF39FF14 : 0xFFFF3B5C;
            } else if (item.id == "botAcc") {
                val.text = "< " + botAccLabels[botAccIndex] + " >";
                val.color = botAccColors[botAccIndex];
            } else if (item.id == "oppDrain") {
                val.text = "< " + drainLabels[drainIndex] + " >";
                val.color = drainColors[drainIndex];
            } else if (item.id == "minHp") {
                val.text = "< " + minHpLabels[minHpIndex] + " >";
                val.color = minHpColors[minHpIndex];
            } else if (item.id == "autoHeal") {
                val.text = "< " + autoHealLabels[autoHealIndex] + " >";
                val.color = autoHealColors[autoHealIndex];
            } else if (item.id == "playback") {
                val.text = "< " + playbackLabels[playbackIndex] + " >";
                val.color = (playbackRates[playbackIndex] == 1.0) ? 0xFF00F0FF : 0xFFFFD700;
            } else if (item.id == "arrowSpeed") {
                val.text = "< " + arrowSpeedLabels[arrowSpeedIndex] + " >";
                val.color = (arrowSpeedIndex == 0) ? 0xFF00F0FF : 0xFFFFD700;
            } else if (item.id == "charSize") {
                val.text = "< " + charSizeLabels[charSizeIndex] + " >";
                val.color = (charSizeIndex == 0) ? 0xFF00F0FF : 0xFFFFD700;
            } else if (item.id == "camZoomPreset") {
                val.text = "< " + camZoomLabels[camZoomPresetIndex] + " >";
                val.color = (camZoomPresetIndex == 0) ? 0xFF00F0FF : 0xFFFFD700;
            } else if (item.id == "comboBoost") {
                val.text = "< " + comboBoostLabels[comboBoostIndex] + " >";
                val.color = (comboBoostIndex == 0) ? 0xFF00F0FF : 0xFFFFD700;
            } else if (item.id == "quickPreset") {
                val.text = presetFeedbackActive ? "[AKTIVIERT!]" : ("< " + presetLabels[presetIndex] + " >");
                val.color = presetFeedbackActive ? 0xFF39FF14 : (presetIndex == 0 ? 0xFF00F0FF : 0xFFFFD700);
            } else if (item.id == "menuTheme") {
                val.text = "< " + th.name + " >";
                val.color = th.primary;
            } else if (item.id == "hitsound") {
                val.text = "< " + hitsoundLabels[hitsoundIndex] + " >";
                val.color = (hitsoundIndex == 0) ? 0xFF00F0FF : 0xFFFFD700;
            } else if (item.id == "skip10") {
                val.text = (skipFwdFeedback != null) ? skipFwdFeedback : "[AUSFÜHREN]";
                val.color = (skipFwdFeedback != null) ? (skipFwdFeedback == "[+10 SEK!]" ? 0xFF39FF14 : 0xFFFF3B5C) : 0xFFFFD700;
            } else if (item.id == "rewind10") {
                val.text = (skipBackFeedback != null) ? skipBackFeedback : "[AUSFÜHREN]";
                val.color = (skipBackFeedback != null) ? (skipBackFeedback == "[-10 SEK!]" ? 0xFF39FF14 : 0xFFFF3B5C) : 0xFFFFD700;
            } else if (item.id == "multiModChaos") {
                val.text = chaosFeedbackActive ? "[CHAOS AKTIV!]" : "[AUSFÜHREN]";
                val.color = chaosFeedbackActive ? 0xFF39FF14 : 0xFFFFD700;
            } else if (item.id == "restartNow" || item.id == "winSong") {
                val.text = "[AUSFÜHREN]";
                val.color = 0xFFFFD700;
            } else if (item.id == "resetAll") {
                val.text = resetFeedbackActive ? "[ZURÜCKGESETZT!]" : "[AUSFÜHREN]";
                val.color = resetFeedbackActive ? 0xFF39FF14 : 0xFFFFD700;
            }
        } else {
            lbl.text = "";
            val.text = "";
        }
    }

    var targetY = listStartY + (selectedIndex * rowStep);
    FlxTween.cancelTweensOf(mmSelBg);
    FlxTween.cancelTweensOf(mmSelBar);
    if (menuOpen) {
        FlxTween.tween(mmSelBg, { y: targetY }, 0.08, { ease: FlxEase.quadOut });
        FlxTween.tween(mmSelBar, { y: targetY }, 0.08, { ease: FlxEase.quadOut });
    } else {
        mmSelBg.y = targetY;
        mmSelBar.y = targetY;
    }
}

function switchTab(newTab) {
    if (newTab < 0) newTab = tabs.length - 1;
    if (newTab >= tabs.length) newTab = 0;
    if (newTab != activeTab) {
        activeTab = newTab;
        selectedIndex = 0;
        playSfx(0, 0.50);
        updateMenuDisplay();
    }
}

function setMenuOpen(state) {
    if (menuOpen == state || !uiReady) return;
    menuOpen = state;

    if (menuOpen) {
        if (tmrRestorePause != null) { tmrRestorePause.cancel(); tmrRestorePause = null; }
        savedCanPause = canPause;
        savedCanAccessDebug = canAccessDebugMenus;
        savedGeneratedMusic = generatedMusic;
        savedStartedCountdown = startedCountdown;
        pausedDuringCountdown = startingSong;
        pausedSongPos = Conductor.songPosition;
        savedMouseVisible = FlxG.mouse.visible;
        savedCamZooming = camZooming;

        canPause = false;
        canAccessDebugMenus = false;
        generatedMusic = false;
        startedCountdown = false;
        camZooming = false;
        FlxG.mouse.visible = true;

        if (strumLines != null) strumLines.active = false;
        setCharactersActive(false);

        if (pausedDuringCountdown) {
            if (startTimer != null && !startTimer.finished) startTimer.active = false;
        } else {
            pauseAudioTracks();
        }

        if (cheats.partyStrobe && strobeFlash != null) {
            FlxTween.cancelTweensOf(strobeFlash);
            strobeFlash.alpha = 0.0;
            strobeFlash.visible = false;
        }

        hoveredTab = -1;
        mmBadge.text = "[PAUSIERT]";
        mmBadge.color = 0xFFFFD700;
        updateMenuDisplay();
        playSfx(1, 0.45);

        var wasHidden = !mmBg.visible;
        for (el in uiElements) {
            FlxTween.cancelTweensOf(el.obj);
            el.obj.visible = true;
            if (wasHidden) {
                el.obj.x = el.homeX + slideOffset;
                el.obj.alpha = 0.0;
            }
            FlxTween.tween(el.obj, { x: el.homeX, alpha: el.targetAlpha }, 0.22, { ease: FlxEase.quartOut });
        }
        FlxTween.cancelTweensOf(mmWatermark);
        FlxTween.tween(mmWatermark, { alpha: 0.0 }, 0.14, { ease: FlxEase.quadOut });
    } else {
        startedCountdown = savedStartedCountdown;
        generatedMusic = savedGeneratedMusic;
        canAccessDebugMenus = savedCanAccessDebug;
        FlxG.mouse.visible = savedMouseVisible;
        if (strumLines != null) strumLines.active = true;
        setCharactersActive(true);
        camZooming = cheats.lockCam ? false : (savedCamZooming || !startingSong);

        if (tmrRestorePause != null) tmrRestorePause.cancel();
        tmrRestorePause = new FlxTimer().start(0.05, function(_) {
            if (!menuOpen && !endingSong) canPause = savedCanPause;
        });

        if (pausedDuringCountdown) {
            Conductor.songPosition = pausedSongPos;
            if (startTimer != null && !startTimer.finished) startTimer.active = true;
        } else {
            resumeAudioTracksSynced(pausedSongPos);
        }

        hoveredTab = -1;
        playSfx(2, 0.45);
        for (el in uiElements) {
            FlxTween.cancelTweensOf(el.obj);
            FlxTween.tween(el.obj, { x: el.homeX + slideOffset, alpha: 0.0 }, 0.16, {
                ease: FlxEase.quartIn,
                onComplete: function(_) {
                    if (!menuOpen) el.obj.visible = false;
                }
            });
        }
        FlxTween.cancelTweensOf(mmWatermark);
        FlxTween.tween(mmWatermark, { alpha: 0.65 }, 0.22, { ease: FlxEase.quadOut });
    }
}

function cycleIdx(cur, maxLen, dir) {
    var nxt = cur + ((dir == -1) ? -1 : 1);
    if (nxt < 0) return maxLen - 1;
    if (nxt >= maxLen) return 0;
    return nxt;
}

function closeMenuImmediateForTransition() {
    menuOpen = false;
    if (tmrRestorePause != null) { tmrRestorePause.cancel(); tmrRestorePause = null; }
    startedCountdown = savedStartedCountdown;
    generatedMusic = savedGeneratedMusic;
    canAccessDebugMenus = savedCanAccessDebug;
    FlxG.mouse.visible = savedMouseVisible;
    if (strumLines != null) strumLines.active = true;
    setCharactersActive(true);
    for (el in uiElements) {
        FlxTween.cancelTweensOf(el.obj);
        el.obj.visible = false;
        el.obj.alpha = 0.0;
    }
    mmWatermark.alpha = 0.0;
}

function applyItemChange(dir) {
    var item = tabs[activeTab].items[selectedIndex];
    if (item == null) return;

    if (item.kind == "toggle") {
        var newVal = !(Reflect.field(cheats, item.id) == true);
        Reflect.setField(cheats, item.id, newVal);
        playSfx(newVal ? 1 : 2, 0.45);

        if (item.id == "botplay" && cheats.botplay) cheats.scoreBot = false;
        else if (item.id == "scoreBot" && cheats.scoreBot) cheats.botplay = false;
        else if (item.id == "bassShake" && !cheats.bassShake) bassShakeIntensity = 0.0;

        applyAllVisualStates();
        savePersistentSettings();
    } else if (item.id == "botAcc") {
        botAccIndex = cycleIdx(botAccIndex, botAccLabels.length, dir);
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "oppDrain") {
        drainIndex = cycleIdx(drainIndex, drainLabels.length, dir);
        if (drainIndex != 0) oppHealthBefore = null;
        if (drainIndex < 2) oppDrainProtected = false;
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "minHp") {
        minHpIndex = cycleIdx(minHpIndex, minHpValues.length, dir);
        enforceMinHp();
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "autoHeal") {
        autoHealIndex = cycleIdx(autoHealIndex, autoHealValues.length, dir);
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "playback") {
        playbackIndex = cycleIdx(playbackIndex, playbackRates.length, dir);
        playbackModified = true;
        applyPlaybackRate();
        playSfx(0, 0.45);
    } else if (item.id == "arrowSpeed") {
        arrowSpeedIndex = cycleIdx(arrowSpeedIndex, arrowSpeedValues.length, dir);
        scrollSpeed = (arrowSpeedIndex == 0) ? defaultSongSpeed : arrowSpeedValues[arrowSpeedIndex];
        playSfx(0, 0.45);
    } else if (item.id == "charSize") {
        charSizeIndex = cycleIdx(charSizeIndex, charSizeValues.length, dir);
        applyCharacterSize();
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "camZoomPreset") {
        camZoomPresetIndex = cycleIdx(camZoomPresetIndex, camZoomLabels.length, dir);
        applyCamZoomPreset();
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "comboBoost") {
        comboBoostIndex = cycleIdx(comboBoostIndex, comboBoostValues.length, dir);
        var bVal = comboBoostValues[comboBoostIndex];
        if (bVal > 0 && combo < bVal) combo = bVal;
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "quickPreset") {
        if (dir == 0) {
            applyQuickPreset(presetIndex);
            playSfx(1, 0.60);
            presetFeedbackActive = true;
            if (tmrPresetLabel != null) tmrPresetLabel.cancel();
            tmrPresetLabel = new FlxTimer().start(0.9, function(_) {
                presetFeedbackActive = false;
                updateMenuDisplay();
            });
        } else {
            presetIndex = cycleIdx(presetIndex, presetLabels.length, dir);
            savePersistentSettings();
            playSfx(0, 0.45);
        }
    } else if (item.id == "menuTheme") {
        themeIndex = cycleIdx(themeIndex, themes.length, dir);
        applyMenuTheme();
        savePersistentSettings();
        playSfx(0, 0.45);
    } else if (item.id == "hitsound") {
        hitsoundIndex = cycleIdx(hitsoundIndex, hitsoundLabels.length, dir);
        savePersistentSettings();
        playSfx(hitsoundIndex == 1 ? 0 : (hitsoundIndex == 2 ? 1 : 2), 0.50);
    } else if (item.id == "multiModChaos") {
        if (dir == 0) {
            triggerMultiModChaosPreset();
            playSfx(1, 0.65);
            chaosFeedbackActive = true;
            if (tmrChaosLabel != null) tmrChaosLabel.cancel();
            tmrChaosLabel = new FlxTimer().start(1.0, function(_) {
                chaosFeedbackActive = false;
                updateMenuDisplay();
            });
        }
    } else if (item.id == "skip10") {
        if (dir == 0 && !endingSong) seekSongByOffset(10000.0, true);
    } else if (item.id == "rewind10") {
        if (dir == 0 && !endingSong) seekSongByOffset(-10000.0, false);
    } else if (item.id == "restartNow") {
        if (dir == 0 && !endingSong) {
            playSfx(1, 0.55);
            closeMenuImmediateForTransition();
            canPause = savedCanPause;
            savePersistentSettings();
            registerSmoothTransition();
            FlxG.resetState();
            return;
        }
    } else if (item.id == "winSong") {
        if (dir == 0 && !endingSong) {
            playSfx(1, 0.60);
            closeMenuImmediateForTransition();
            if (pausedDuringCountdown) {
                if (startTimer != null && !startTimer.finished) startTimer.active = true;
            } else {
                resumeAudioTracksSynced(pausedSongPos);
            }
            savePersistentSettings();
            endSong();
            if (!endingSong) canPause = savedCanPause;
            return;
        }
    } else if (item.id == "resetAll") {
        if (dir == 0) {
            for (k in Reflect.fields(cheats)) Reflect.setField(cheats, k, false);
            botAccIndex = 0;
            drainIndex = 1;
            minHpIndex = 0;
            autoHealIndex = 0;
            charSizeIndex = 0;
            themeIndex = 0;
            hitsoundIndex = 0;
            presetIndex = 0;
            camZoomPresetIndex = 0;
            comboBoostIndex = 0;
            bassShakeIntensity = 0.0;
            oppHealthBefore = null;
            oppDrainProtected = false;
            applyAllVisualStates();
            savePersistentSettings();
            playSfx(1, 0.55);
            resetFeedbackActive = true;
            if (tmrResetLabel != null) tmrResetLabel.cancel();
            tmrResetLabel = new FlxTimer().start(1.0, function(_) {
                resetFeedbackActive = false;
                updateMenuDisplay();
            });
        }
    }

    updateMenuDisplay();
}

// ============================================================================
//  Codename Engine Callbacks
// ============================================================================
function create() {
    buildRainbowPalette();
    loadPersistentSettings();

    for (t in 0...8) {
        var col = t % 4;
        var row = Std.int(t / 4);
        tabX.push(panelX + 10 + col * (tabW + tabGap));
        tabY.push((row == 0) ? tabBarY1 : tabBarY2);
    }
}

function onNoteCreation(event) {
    var n = event.note;
    if (n == null) return;
    var sl = n.strumLine;
    var kc = (sl != null && sl.members != null && sl.members.length > 0) ? sl.members.length : 4;
    var origDir = event.strumID % kc;
    var newDir = origDir;

    if (n.isSustainNote && n.prevNote != null) {
        var pIdx = randNoteRefs.indexOf(n.prevNote);
        newDir = (pIdx >= 0) ? randNewDirs[pIdx] : (n.prevNote.noteData % kc);
    } else {
        if (Math.abs(n.strumTime - lastRandTime) >= 5.0) {
            lastRandTime = n.strumTime;
            usedRandLanes = [];
            for (k in 0...kc) usedRandLanes.push(false);
        }
        var pool = [];
        for (d in 0...kc) {
            if (!usedRandLanes[d]) pool.push(d);
        }
        if (pool.length == 0) {
            for (d in 0...kc) pool.push(d);
        }
        newDir = pool[FlxG.random.int(0, pool.length - 1)];
        usedRandLanes[newDir] = true;
    }

    randNoteRefs.push(n);
    randOrigDirs.push(origDir);
    randNewDirs.push(newDir);

    if (cheats.randomizer && !n.avoid && isHumanStrumLine(sl)) {
        event.strumID = newDir;
        n.noteData = newDir;
    }
}

function postCreate() {
    // Eigene, oberste Kamera für das komplette PlayGamesJP-Menü
    menuCam = new FlxCamera();
    menuCam.bgColor = 0;
    FlxG.cameras.add(menuCam, false);

    mousePt = FlxPoint.get();

    defaultSongSpeed = scrollSpeed;
    origDefaultCamZoom = defaultCamZoom;
    savedCamZooming = camZooming;
    origDownScroll = downscroll;
    flippedDownScroll = origDownScroll;
    playbackIndex = 2;
    playbackModified = false;
    arrowSpeedIndex = 0;

    if (healthBarBG != null) origHudVis.healthBarBG = healthBarBG.visible;
    if (healthBar != null) origHudVis.healthBar = healthBar.visible;
    if (iconP1 != null) origHudVis.iconP1 = iconP1.visible;
    if (iconP2 != null) origHudVis.iconP2 = iconP2.visible;
    if (scoreTxt != null) origHudVis.scoreTxt = scoreTxt.visible;
    if (missesTxt != null) origHudVis.missesTxt = missesTxt.visible;
    if (accuracyTxt != null) origHudVis.accuracyTxt = accuracyTxt.visible;

    captureOriginalStrums(false);

    if (boyfriend != null) {
        origBfScaleX = boyfriend.scale.x;
        origBfScaleY = boyfriend.scale.y;
        origBfHeight = boyfriend.height;
    }
    if (dad != null) {
        origDadScaleX = dad.scale.x;
        origDadScaleY = dad.scale.y;
        origDadHeight = dad.height;
    }

    // Hintergrund-Overlays (hinter dem Menü auf menuCam)
    strobeFlash = makeOvSprite(0, 0, 1280, 720, 0xFFFFFFFF, 0.0, false);
    hypnoVeil   = makeOvSprite(0, 0, 1280, 720, 0xFF7E22CE, 0.0, false);
    inkSplats = [];
    for (k in 0...5) {
        inkSplats.push(makeOvSprite(500, 50, 145, 130, 0xFF050508, 0.0, false));
    }

    // Hypno-Pendel oben mittig
    hypnoAnchor = makeOvSprite(634, 14, 12, 12, 0xFFD8B4FE, 0.95, false);
    hypnoRod    = makeOvSprite(638, 20, 4, 86, 0xFFE9D5FF, 0.95, false);
    hypnoRod.origin.set(2, 0);
    hypnoRing   = makeOvSprite(620, 90, 40, 40, 0xFFFDE047, 0.95, false);
    hypnoBob    = makeOvSprite(624, 94, 32, 32, 0xFFA855F7, 1.0, false);
    hypnoHint   = makeOvText("", 360, 460, 144, 12, 0xFFE9D5FF, 1, 0xFF2E0854, "center", false);

    // Live-Stats HUD & Millisekunden-Offset-Anzeige
    statsBorder = makeOvSprite(972, 14, 294, 90, 0xFFFFFFFF, 0.90, false);
    statsBg     = makeOvSprite(974, 16, 290, 86, 0xFF0B0E17, 0.85, false);
    statsTitle  = makeOvText("LIVE STATS", 274, 982, 20, 12, 0xFF00F0FF, 1, 0xFF05070D, "left", false);
    statsTxt    = makeOvText("", 274, 982, 38, 13, 0xFFFFFFFF, 1, 0xFF05070D, "left", false);
    msTxt       = makeOvText("0ms", 220, 530, 310, 22, 0xFF39FF14, 2, 0xFF05070D, "center", false);

    // Boss-Ausweich-Warnschild (SPACE)
    dodgeBorder = makeOvSprite(390, 148, 500, 76, 0xFFFFFFFF, 1.0, false);
    dodgeBg     = makeOvSprite(393, 151, 494, 70, 0xFF1A050A, 0.94, false);
    dodgeBarBg  = makeOvSprite(408, 202, 464, 10, 0xFF3A0D16, 1.0, false);
    dodgeBar    = makeOvSprite(408, 202, 464, 10, 0xFFFFFFFF, 1.0, false);
    dodgeBar.origin.set(0, 0);
    dodgeTxt    = makeOvText("", 494, 393, 156, 19, 0xFFFFFFFF, 2, 0xFF450000, "center", false);
    dodgeSub    = makeOvText("", 494, 393, 181, 12, 0xFFFF99AA, 1, 0xFF220000, "center", false);

    // Indie-Cross Klingen-Angriff (SHIFT / SPACE)
    indieBorder = makeOvSprite(780, 250, 360, 82, 0xFFFFFFFF, 1.0, false);
    indieBg     = makeOvSprite(783, 253, 354, 76, 0xFF1E0C00, 0.94, false);
    indieBlade  = makeOvSprite(796, 263, 14, 36, 0xFFFF3300, 1.0, false);
    indieBlade.angle = 25;
    indieBarBg  = makeOvSprite(798, 310, 324, 9, 0xFF3D1A00, 1.0, false);
    indieBar    = makeOvSprite(798, 310, 324, 9, 0xFFFFFFFF, 1.0, false);
    indieBar.origin.set(0, 0);
    indieTxt    = makeOvText("", 310, 816, 258, 18, 0xFFFFD700, 2, 0xFF441100, "center", false);
    indieSub    = makeOvText("", 310, 816, 282, 12, 0xFFFFFFFF, 1, 0xFF220000, "center", false);

    // Taste Vereisen (Eis-Box + Banner)
    iceBox       = makeOvSprite(732, 50, 108, 108, 0xFF7DF9FF, 0.55, false);
    iceTxt       = makeOvText("4x", 108, 732, 86, 24, 0xFFFFFFFF, 2, 0xFF003B5C, "center", false);
    iceBannerBg  = makeOvSprite(440, 232, 400, 28, 0xFF04293A, 0.90, false);
    iceBannerTxt = makeOvText("", 400, 440, 238, 13, 0xFF7DF9FF, 1, 0xFF001524, "center", false);

    // Wasserzeichen (sichtbar wenn Menü geschlossen)
    mmWatermark = makeOvText("PlayGamesJP [1]", 300, 14, 10, 13, 0xFF00F0FF, 1, 0xFF05070D, "left", true);
    mmWatermark.alpha = 0.65;

    // Hauptmenü-Panel (PlayGamesJP - CODENAME v6.1, komplett auf menuCam)
    mmGlowOuter    = createMenuSprite(panelX - 3, panelY - 3, panelW + 6, panelH + 6, 0xFFFFFFFF, 0.65);
    mmBorderCyan   = createMenuSprite(panelX - 1, panelY - 1, panelW + 2, panelH + 2, 0xFFFFFFFF, 0.95);
    mmBg           = createMenuSprite(panelX, panelY, panelW, panelH, 0xFF0B0E17, 0.92);
    mmHeaderBg     = createMenuSprite(panelX, panelY, panelW, headerH, 0xFF121829, 0.95);
    mmHeaderAccent = createMenuSprite(panelX, panelY, 6, headerH, 0xFFFFFFFF, 1.0);
    mmHeaderLineL  = createMenuSprite(panelX, panelY + headerH - 2, Std.int(panelW / 2), 2, 0xFFFFFFFF, 0.95);
    mmHeaderLineR  = createMenuSprite(panelX + Std.int(panelW / 2), panelY + headerH - 2, Std.int(panelW / 2), 2, 0xFFFFFFFF, 0.95);

    for (t in 0...tabs.length) {
        mmTabBg.push(createMenuSprite(tabX[t], tabY[t], tabW, tabH, 0xFFFFFFFF, 0.95));
        mmTabLine.push(createMenuSprite(tabX[t], tabY[t] + tabH - 3, tabW, 3, 0xFFFFFFFF, 1.0));
        mmTabTxt.push(createMenuText(tabs[t].title, tabW, tabX[t], tabY[t] + 5, 11, 0xFFFFFFFF, 1, 0xFF05070D, "center", 1.0));
    }

    mmSelBg      = createMenuSprite(panelX + 8, listStartY, panelW - 16, rowH, 0xFFFFFFFF, 0.92);
    mmSelBar     = createMenuSprite(panelX + 8, listStartY, 4, rowH, 0xFFFFFFFF, 1.0);
    mmFooterLine = createMenuSprite(panelX + 12, footerY - 2, panelW - 24, 1, 0xFF2B3960, 0.90);
    mmFooterBg   = createMenuSprite(panelX, footerY, panelW, footerH, 0xFF080A12, 0.92);

    mmTitle    = createMenuText("PlayGamesJP - CODENAME v6.1", panelW - 130, panelX + 18, panelY + 5, 20, 0xFF00F0FF, 2, 0xFF05070D, "left", 1.0);
    mmSubtitle = createMenuText("COMMUNITY MULTI-MOD EDITION  |  8 KLASSEN", panelW - 36, panelX + 19, panelY + 31, 11, 0xFFD183FF, 1, 0xFF05070D, "left", 1.0);
    mmBadge    = createMenuText("[PAUSIERT]", panelW - 32, panelX + 16, panelY + 10, 12, 0xFFFFD700, 1, 0xFF05070D, "right", 0.95);

    for (i in 0...maxRows) {
        var rowY = listStartY + (i * rowStep) + 3;
        mmLabels.push(createMenuText("", 365, panelX + 20, rowY, 14, 0xFFB8C4DB, 1, 0xFF05070D, "left", 1.0));
        mmVals.push(createMenuText("", panelW - 40, panelX + 20, rowY, 14, 0xFFFFFFFF, 1, 0xFF05070D, "right", 1.0));
    }

    mmFooterText = createMenuText("[1 / INSERT] Menü | [Q / E] Klasse wechseln | [↑↓] Option | [←→ / ENTER] Ändern", panelW - 16, panelX + 8, footerY + 6, 11, 0xFF9AA8C7, 1, 0xFF05070D, "center", 1.0);

    var boost = comboBoostValues[comboBoostIndex];
    if (boost > 0) combo = boost;

    lastPlayOpponentState = cheats.playOpponent;
    applyAllVisualStates();
    uiReady = true;
    updateMenuDisplay();
}

function onSongStart() {
    captureOriginalStrums(true);
    if (playbackModified) applyPlaybackRate();
}

function onSubstateClose() {
    if (uiReady && !menuOpen) {
        var hIdx = getHumanStrumLineIndex();
        if (hIdx >= 0 && strumLines != null && strumLines.members[hIdx] != null) {
            var nativeBot = strumLines.members[hIdx].cpu;
            if (nativeBot) {
                cheats.botplay = true;
                cheats.scoreBot = false;
            } else {
                cheats.botplay = false;
            }
            savePersistentSettings();
            updateMenuDisplay();
        }
    }
}

function beatHit(curBeat) {
    if (menuOpen || endingSong) return;

    if (cheats.partyStrobe && strobeFlash != null) {
        strobeIndex = (strobeIndex + 1) % strobeColors.length;
        FlxTween.cancelTweensOf(strobeFlash);
        strobeFlash.visible = true;
        strobeFlash.color = strobeColors[strobeIndex];
        strobeFlash.alpha = 0.22;
        var dur = Math.max(0.15, (Conductor.crochet / 1000.0) * 0.85);
        FlxTween.tween(strobeFlash, { alpha: 0.0 }, dur, {
            ease: FlxEase.quadOut,
            onComplete: function(_) {
                if (strobeFlash.alpha <= 0.01) strobeFlash.visible = false;
            }
        });
    }

    if (cheats.hypnoPendulum && curBeat > 0) {
        var m = curBeat % 4;
        if (m == 0) {
            if (hypnoCyclePrompted && !hypnoPressedInCycle) {
                hypnoVeilAlpha = Math.min(0.62, hypnoVeilAlpha + 0.16);
                hypnoVeil.alpha = hypnoVeilAlpha;
                if (!cheats.godMode) {
                    var minFloor = Math.max(0.04, minHpValues[minHpIndex]);
                    health = Math.max(minFloor, health - 0.14);
                }
                playSfx(2, 0.35);
            }
            hypnoCyclePrompted = true;
            hypnoPressedInCycle = false;
            hypnoHint.text = "JETZT [SPACE] IM TAKT DRÜCKEN!";
            hypnoHint.color = 0xFFFDE047;
        } else if (m == 2 && hypnoPressedInCycle) {
            hypnoHint.text = "PENDEL: DRÜCKE [SPACE] ALLE 4 BEATS!";
            hypnoHint.color = 0xFFE9D5FF;
        }
    }

    if (cheats.dodgeBoss && !dodgeActive && curBeat > 0 && (curBeat % 16 == 0)) showDodgeWarning();
    if (cheats.inkSabotage && curBeat > 0 && (curBeat % 16 == 0)) triggerInkSabotage();
    if (cheats.liveScrollFlip && curBeat > 0 && (curBeat % 16 == 0)) {
        flippedDownScroll = !flippedDownScroll;
        downscroll = flippedDownScroll;
        applyStrumStates();
    }
    if (cheats.indieBlade && !indieActive && curBeat > 0 && (curBeat % 20 == 0)) showIndieWarning();
    if (cheats.iceFreeze && !iceActive && curBeat > 0 && (curBeat % 24 == 0)) triggerIceFreeze();
}

function update(elapsed) {
    fpsFrames += 1;
    fpsTimer += elapsed;
    if (fpsTimer >= 0.25) {
        currentFps = Math.round(fpsFrames / fpsTimer);
        fpsFrames = 0;
        fpsTimer = 0.0;
    }

    if (FlxG.keys.justPressed.ONE || FlxG.keys.justPressed.INSERT) {
        setMenuOpen(!menuOpen);
    } else if (menuOpen && FlxG.keys.justPressed.ESCAPE) {
        setMenuOpen(false);
    }

    if (!menuOpen) {
        // Auto-Copilot (+ Score) prüft Noten VOR Strums.update(), damit keine Note 'tooLate' wird
        if (cheats.scoreBot && !cheats.botplay && generatedMusic && !inCutscene && !endingSong) {
            var hIdx = getHumanStrumLineIndex();
            var hSl = (hIdx >= 0 && strumLines != null) ? strumLines.members[hIdx] : null;
            if (hSl != null && !hSl.cpu && hSl.notes != null) {
                var sPos = Conductor.songPosition;
                var hitList = [];
                for (n in hSl.notes.members) {
                    if (n == null || n.wasGoodHit || n.tooLate || n.avoid) continue;
                    var diff = n.strumTime - sPos;
                    var win = n.isSustainNote ? 18.0 : (botAccIndex == 0 ? 18.0 : (40.0 + FlxG.random.int(-10, 10)));
                    if (diff <= win) hitList.push(n);
                }
                for (n in hitList) {
                    if (!n.wasGoodHit) {
                        var kc = (hSl.members != null && hSl.members.length > 0) ? hSl.members.length : 4;
                        var dir = n.noteData % kc;
                        goodNoteHit(hSl, n);
                        var st = getHumanStrum(dir);
                        if (st != null) {
                            st.press(Conductor.songPosition);
                            if (st.animation != null && st.animation.exists("confirm")) {
                                st.playAnim("confirm", true);
                            }
                        }
                    }
                }
            }
        }

        // Boss-Mechaniken
        if (cheats.hypnoPendulum) {
            if (FlxG.keys.justPressed.SPACE && hypnoCyclePrompted && !hypnoPressedInCycle) {
                hypnoPressedInCycle = true;
                hypnoVeilAlpha = Math.max(0.0, hypnoVeilAlpha - 0.18);
                hypnoVeil.alpha = hypnoVeilAlpha;
                hypnoHint.text = "GUT! TAKT GETROFFEN!";
                hypnoHint.color = 0xFF39FF14;
                playSfx(0, 0.35);
            }
            if (hypnoVeilAlpha > 0.18 && !cheats.godMode) {
                var minFloor = Math.max(0.04, minHpValues[minHpIndex]);
                if (health > minFloor) health = Math.max(minFloor, health - (0.04 * elapsed));
            }
        }

        if (dodgeActive) {
            if (FlxG.keys.justPressed.SPACE) {
                dodgeActive = false;
                playSfx(1, 0.65);
                if (boyfriend != null && boyfriend.hasAnimation("dodge")) boyfriend.playAnim("dodge", true);
                if (camGame != null) camGame.shake(0.005, 0.14);
                dodgeBorder.color = 0xFF39FF14;
                dodgeBar.color = 0xFF39FF14;
                dodgeTxt.text = "AUSGEWICHEN!";
                dodgeTxt.color = 0xFF39FF14;
                dodgeSub.text = "SAUBER REAGIERT!";
                dodgeSub.color = 0xFFB5FFAA;
                if (tmrHideDodge != null) tmrHideDodge.cancel();
                tmrHideDodge = new FlxTimer().start(0.45, function(_) {
                    if (!dodgeActive) hideDodgeWarning();
                });
            } else {
                dodgeTimer -= elapsed;
                dodgeBar.scale.x = Math.max(0.01, dodgeTimer / 0.80);
                if (dodgeTimer <= 0.0) {
                    hideDodgeWarning();
                    playSfx(2, 0.80);
                    if (camGame != null) camGame.shake(0.018, 0.25);
                    if (menuCam != null) menuCam.flash(0xFFFF0000, 0.35, null, true);
                    if (!cheats.godMode) {
                        health -= 1.0;
                        enforceMinHp();
                    }
                }
            }
        }

        if (indieActive) {
            if (FlxG.keys.justPressed.SHIFT || FlxG.keys.justPressed.SPACE) {
                indieActive = false;
                playSfx(1, 0.65);
                if (boyfriend != null && boyfriend.hasAnimation("dodge")) boyfriend.playAnim("dodge", true);
                if (camGame != null) camGame.shake(0.006, 0.12);
                indieBorder.color = 0xFF39FF14;
                indieBar.color = 0xFF39FF14;
                indieTxt.text = "PARIERT!";
                indieTxt.color = 0xFF39FF14;
                indieSub.text = "KLINGE ABGEWEHRT!";
                if (tmrHideIndie != null) tmrHideIndie.cancel();
                tmrHideIndie = new FlxTimer().start(0.45, function(_) {
                    if (!indieActive) hideIndieWarning();
                });
            } else {
                indieTimer -= elapsed;
                indieBar.scale.x = Math.max(0.01, indieTimer / 0.85);
                if (indieTimer <= 0.0) {
                    hideIndieWarning();
                    playSfx(2, 0.80);
                    if (camGame != null) camGame.shake(0.016, 0.22);
                    if (menuCam != null) menuCam.flash(0xFFFF5500, 0.32, null, true);
                    if (!cheats.godMode) {
                        health -= 0.8;
                        enforceMinHp();
                    }
                }
            }
        }

        if (iceActive) {
            var pressedIceKey = false;
            var lMod = frozenLane % 4;
            if (lMod == 0 && controls.NOTE_LEFT_P) pressedIceKey = true;
            else if (lMod == 1 && controls.NOTE_DOWN_P) pressedIceKey = true;
            else if (lMod == 2 && controls.NOTE_UP_P) pressedIceKey = true;
            else if (lMod == 3 && controls.NOTE_RIGHT_P) pressedIceKey = true;

            if (pressedIceKey) {
                iceHitsLeft -= 1;
                playSfx(0, 0.45);
                if (iceHitsLeft <= 0) {
                    unfreezeIce();
                    playSfx(1, 0.55);
                } else {
                    iceTxt.text = iceHitsLeft + "x";
                    var lName = frozenLane < laneLabelsDE.length ? laneLabelsDE[frozenLane] : ("TASTE " + (frozenLane + 1));
                    iceBannerTxt.text = "TASTE [" + lName + "] VEREIST! (" + iceHitsLeft + "x HÄMMERN!)";
                }
            }
        }

        // Passives Auto-Heal
        if (!cheats.godMode && !endingSong) {
            var healSpeed = autoHealValues[autoHealIndex];
            if (healSpeed > 0.0 && health > 0.0 && health < maxHealth) {
                health = Math.min(maxHealth, health + (healSpeed * elapsed));
            }
        }
    } else {
        // Spiel während offenem Menü echt pausiert halten
        canPause = false;
        canAccessDebugMenus = false;
        generatedMusic = false;
        startedCountdown = false;
        Conductor.songPosition = pausedSongPos;
        if (!pausedDuringCountdown) {
            if ((FlxG.sound.music != null && FlxG.sound.music.playing) || (inst != null && inst.playing)) {
                pauseAudioTracks();
            }
        }

        // Klassen-Navigation über Q / E / TAB
        if (FlxG.keys.justPressed.Q) {
            switchTab(activeTab - 1);
        } else if (FlxG.keys.justPressed.E || FlxG.keys.justPressed.TAB) {
            switchTab(activeTab + 1);
        }

        var curItems = tabs[activeTab].items;
        if (FlxG.keys.justPressed.UP) {
            selectedIndex = (selectedIndex <= 0) ? (curItems.length - 1) : (selectedIndex - 1);
            playSfx(0, 0.45);
            updateMenuDisplay();
        } else if (FlxG.keys.justPressed.DOWN) {
            selectedIndex = (selectedIndex >= curItems.length - 1) ? 0 : (selectedIndex + 1);
            playSfx(0, 0.45);
            updateMenuDisplay();
        } else if (FlxG.keys.justPressed.LEFT) {
            applyItemChange(-1);
        } else if (FlxG.keys.justPressed.RIGHT) {
            applyItemChange(1);
        } else if (FlxG.keys.justPressed.ENTER) {
            applyItemChange(0);
        }

        // Maus-Hover & -Klicks auf Tabs und Zeilen (auf menuCam)
        if (mousePt != null) {
            FlxG.mouse.getScreenPosition(menuCam, mousePt);
            var mx = mousePt.x;
            var my = mousePt.y;

            var newHover = -1;
            for (t in 0...tabs.length) {
                if (mx >= tabX[t] && mx <= (tabX[t] + tabW) && my >= tabY[t] && my <= (tabY[t] + tabH)) {
                    newHover = t;
                    if (FlxG.mouse.justPressed) switchTab(t);
                    break;
                }
            }
            if (newHover != hoveredTab) {
                hoveredTab = newHover;
                updateMenuDisplay();
            }

            var rX = panelX + 8;
            var rW = panelW - 16;
            for (i in 0...curItems.length) {
                var rY = listStartY + (i * rowStep);
                if (mx >= rX && mx <= (rX + rW) && my >= rY && my <= (rY + rowH)) {
                    if (FlxG.mouse.justPressed) {
                        selectedIndex = i;
                        applyItemChange(0);
                    } else if (FlxG.mouse.justPressedRight) {
                        selectedIndex = i;
                        applyItemChange(-1);
                    }
                    break;
                }
            }
        }
    }

    if (cheats.godMode) {
        health = maxHealth;
    } else {
        enforceMinHp();
    }

    if (arrowSpeedIndex > 0) {
        var tSpd = arrowSpeedValues[arrowSpeedIndex];
        if (Math.abs(scrollSpeed - tSpd) > 0.001) scrollSpeed = tSpd;
    }
}

function postUpdate(elapsed) {
    if (menuOpen) {
        Conductor.songPosition = pausedSongPos;
        if (!pausedDuringCountdown) {
            if ((FlxG.sound.music != null && FlxG.sound.music.playing) || (inst != null && inst.playing)) {
                pauseAudioTracks();
            }
        }
    }

    if (drainIndex == 0 && oppHealthBefore != null) {
        if (health < oppHealthBefore) health = oppHealthBefore;
        oppHealthBefore = null;
    } else if (drainIndex >= 2 && oppDrainProtected) {
        var minClamp = Math.max(0.02, minHpValues[minHpIndex]);
        if (!cheats.godMode && health < minClamp) health = minClamp;
        oppDrainProtected = false;
    } else {
        oppHealthBefore = null;
        oppDrainProtected = false;
    }

    // Auto-Idle Fix für Weekend-1 / Blazin' Spezial-Animationen (Spritesheet & Animate Atlas)
    if (pgjpSpecialAnim && boyfriend != null) {
        var finished = false;
        var handledAtlas = false;
        try {
            if (boyfriend.isAnimateAtlas && boyfriend.animateAtlas != null && boyfriend.animateAtlas.anim != null) {
                handledAtlas = true;
                finished = boyfriend.animateAtlas.anim.finished;
            }
        } catch (e:Dynamic) {}
        if (!handledAtlas && boyfriend.animation != null && boyfriend.animation.curAnim != null) {
            finished = boyfriend.animation.curAnim.finished;
        }
        if (finished) {
            pgjpSpecialAnim = false;
            if (boyfriend.hasAnimation("idle")) boyfriend.playAnim("idle", true);
            else boyfriend.dance();
        }
    }

    // Modcharts, Pendel & Kamera-Neigung / Kopfstand
    var beatPhase = curBeatFloat;
    if (Math.isNaN(beatPhase)) {
        beatPhase = Conductor.songPosition / Math.max(1.0, Conductor.crochet);
    }

    if (cheats.hypnoPendulum) {
        var angDeg = Math.sin(beatPhase * Math.PI * 0.5) * 42.0;
        var rad = angDeg * (Math.PI / 180.0);
        hypnoRod.angle = angDeg;
        var bobX = 640.0 - (Math.sin(rad) * 86.0);
        var bobY = 20.0 + (Math.cos(rad) * 86.0);
        hypnoRing.x = bobX - 20.0;
        hypnoRing.y = bobY - 20.0;
        hypnoBob.x = bobX - 16.0;
        hypnoBob.y = bobY - 16.0;
    }

    if (cheats.camTilt) {
        if (camHUD != null) camHUD.angle = (cheats.headstand180 ? 180.0 : 0.0) + (Math.sin(beatPhase * Math.PI * 0.5) * 6.5);
        if (camGame != null) camGame.angle = Math.sin(beatPhase * Math.PI * 0.5) * 4.5;
    } else if (cheats.headstand180) {
        if (camHUD != null) camHUD.angle = 180.0;
    }

    if (!menuOpen) {
        if (cheats.bassShake && bassShakeIntensity > 0.2) {
            bassShakeIntensity = bassShakeIntensity * Math.max(0.0, 1.0 - (elapsed * 14.0));
        } else {
            bassShakeIntensity = 0.0;
        }
    }

    // Strums nur verändern, wenn entsprechende Optionen aktiv sind
    if (strumLines != null && strumLines.members != null) {
        var hIdx = getHumanStrumLineIndex();
        var hideOppActive = cheats.middleScroll || cheats.hideOppStrums;
        var posModActive = cheats.waveStrums || cheats.tornadoStrums || cheats.bassShake || cheats.mirrorMode || cheats.middleScroll || cheats.playOpponent;

        if (hideOppActive) {
            for (slIdx in 0...strumLines.members.length) {
                if (slIdx == hIdx) continue;
                var sl = strumLines.members[slIdx];
                if (sl != null && sl.members != null) {
                    for (st in sl.members) {
                        if (st != null) st.alpha = 0.0;
                    }
                }
            }
        }

        if (posModActive) {
            strumPosDirty = true;
            for (slIdx in 0...strumLines.members.length) {
                var sl = strumLines.members[slIdx];
                if (sl == null || sl.members == null) continue;
                var isHuman = (slIdx == hIdx);
                if (!isHuman && hideOppActive) continue;

                for (d in 0...sl.members.length) {
                    var st = sl.members[d];
                    if (st == null) continue;
                    var baseX = getBaseStrumX(slIdx, d);
                    var baseY = (origStrumY[slIdx] != null && d < origStrumY[slIdx].length) ? origStrumY[slIdx][d] : 50.0;
                    var offX = 0.0;
                    var offY = 0.0;

                    if (isHuman) {
                        if (cheats.waveStrums) offY += Math.sin((beatPhase * Math.PI) + (d * 0.75)) * 18.0;
                        if (cheats.tornadoStrums) {
                            offX += Math.cos((beatPhase * Math.PI * 1.25) + (d * 1.1)) * 36.0;
                            offY += Math.sin((beatPhase * Math.PI * 1.25) + (d * 1.1)) * 30.0;
                        }
                    } else {
                        if (cheats.waveStrums) offY += Math.sin((beatPhase * Math.PI) + (d * 0.75)) * 14.0;
                        if (cheats.tornadoStrums) {
                            offX += Math.cos((beatPhase * Math.PI * 1.25) + (d * 1.1)) * 24.0;
                            offY += Math.sin((beatPhase * Math.PI * 1.25) + (d * 1.1)) * 20.0;
                        }
                    }
                    if (!menuOpen && bassShakeIntensity > 0.0) {
                        offX += FlxG.random.float(-1.0, 1.0) * bassShakeIntensity;
                        offY += FlxG.random.float(-1.0, 1.0) * bassShakeIntensity;
                    }
                    st.x = baseX + offX;
                    st.y = baseY + offY;
                }
            }
        }

        if (iceActive) {
            var fst = getHumanStrum(frozenLane);
            var fx = fst != null ? fst.x : 732.0;
            var fy = fst != null ? fst.y : 50.0;
            iceBox.x = fx + 2.0;
            iceBox.y = fy + 2.0;
            iceTxt.x = fx + 2.0;
            iceTxt.y = fy + 38.0;
            if (fst != null) fst.color = 0xFF7DF9FF;
        }

        if (cheats.rainbowArrows) {
            rainbowDirty = true;
            if (!menuOpen) rainbowTimer += (elapsed * 24.0);
            var pLen = rainbowPalette.length;
            for (slIdx in 0...strumLines.members.length) {
                var sl = strumLines.members[slIdx];
                if (sl == null || sl.members == null) continue;
                var isHuman = (slIdx == hIdx);
                if (!isHuman && hideOppActive) continue;
                for (d in 0...sl.members.length) {
                    var st = sl.members[d];
                    if (st == null) continue;
                    if (isHuman && iceActive && d == frozenLane) continue;
                    var pIdx = Std.int(rainbowTimer + (d * 5)) % pLen;
                    if (pIdx < 0) pIdx += pLen;
                    st.color = rainbowPalette[pIdx];
                }
            }
        }

        if (hideOppActive || cheats.stealthNotes || cheats.rainbowArrows) {
            var pLen = rainbowPalette.length;
            for (slIdx in 0...strumLines.members.length) {
                var sl = strumLines.members[slIdx];
                if (sl == null || sl.notes == null) continue;
                var isHuman = (slIdx == hIdx);
                var hideThisSl = (!isHuman) && hideOppActive;
                sl.notes.forEachAlive(function(n) {
                    if (n == null) return;
                    if (hideThisSl) {
                        n.visible = false;
                    } else {
                        if (isHuman && cheats.stealthNotes) {
                            n.alpha = n.isSustainNote ? 0.18 : 0.22;
                        }
                        if (cheats.rainbowArrows) {
                            var dir = n.noteData % 4;
                            var pIdx = Std.int(rainbowTimer + (dir * 5)) % pLen;
                            if (pIdx < 0) pIdx += pLen;
                            n.color = rainbowPalette[pIdx];
                        }
                    }
                });
            }
        }
    }

    if (cheats.liveStats) {
        var acc = Math.max(0.0, accuracy * 100.0);
        var curMs = Math.max(0.0, menuOpen ? pausedSongPos : Conductor.songPosition);
        var totMs = getMusicLengthMs();
        var cSec = Std.int(curMs / 1000.0);
        var tSec = Std.int(totMs / 1000.0);
        statsTxt.text =
            "BPM: " + Math.round(Conductor.bpm) + "   |   FPS: " + currentFps + "\n" +
            "Genauigkeit: " + format2Dec(acc) + "%\n" +
            "Song-Zeit: " + Std.int(cSec / 60) + ":" + pad2(cSec % 60) + " / " + Std.int(tSec / 60) + ":" + pad2(tSec % 60);
    }

    if (cheats.godMode) {
        health = maxHealth;
    } else {
        enforceMinHp();
    }

    if (cheats.hideHud) applyHudVisibility();
    if (cheats.lockCam) {
        camZooming = false;
        if (camGame != null) {
            camGame.zoom = lockedCamZoom;
            camGame.shake(0, 0);
        }
        if (camHUD != null) {
            camHUD.zoom = 1.0;
            camHUD.shake(0, 0);
        }
    }
}

function onNoteHit(event) {
    if (event == null || event.note == null || event.note.strumLine == null) return;
    var n = event.note;
    if (!isHumanStrumLine(n.strumLine)) return;

    if (drainIndex == 0 && oppHealthBefore != null) {
        if (health < oppHealthBefore) health = oppHealthBefore;
        oppHealthBefore = null;
    }
    enforceMinHp();

    if (cheats.scoreBot && !cheats.botplay) {
        var rc = 0;
        if (botAccIndex == 1 && FlxG.random.int(1, 100) > 85) {
            rc = 1;
        } else if (botAccIndex == 2) {
            var r = FlxG.random.int(1, 100);
            rc = (r > 96) ? 2 : ((r > 67) ? 1 : 0);
        }
        var ratingNames = ["sick", "good", "bad"];
        var scores      = [350, 200, 100];
        var accVals     = [1.0, 0.67, 0.34];

        if (!n.isSustainNote) {
            event.rating = ratingNames[rc];
            event.score = scores[rc];
            event.accuracy = accVals[rc];
            event.countScore = true;
            event.displayRating = true;
            event.displayCombo = true;
            event.misses = false;
            event.showSplash = (rc == 0 && Options.splashesEnabled);
        } else {
            event.misses = false;
        }

        // Komplettes Weekend-1 / Blazin' Combat-Animation-Mapping
        var combatAnim = getWeekend1CombatAnim(event.noteType);
        if (combatAnim != null && boyfriend != null) {
            var resolved = resolveWeekend1Anim(combatAnim);
            if (resolved != null) {
                event.animCancelled = true;
                boyfriend.playAnim(resolved, true);
                pgjpSpecialAnim = (resolved != "idle" && resolved != "danceLeft");
            }
        }
    } else if (cheats.alwaysSick && !n.isSustainNote) {
        event.rating = "sick";
        event.score = 350;
        event.accuracy = 1.0;
        event.misses = false;
        event.showSplash = Options.splashesEnabled;
    }

    if (cheats.lifeSteal) {
        var absGain = Math.abs(event.healthGain) + 0.023;
        event.healthGain = (n.strumLine.opponentSide) ? -absGain : absGain;
    } else if (cheats.playOpponent && n.strumLine.opponentSide) {
        event.healthGain = -Math.abs(event.healthGain);
    }

    if (!n.isSustainNote) {
        if (hitsoundIndex == 1) playSfx(0, 0.55);
        else if (hitsoundIndex == 2) playSfx(1, 0.45);

        if (cheats.msOffsetDisplay) {
            showMsOffsetPopup(Math.round(Conductor.songPosition - n.strumTime));
        }
    }
}

function onDadHit(event) {
    if (event == null || event.note == null) return;
    var n = event.note;
    if (isHumanStrumLine(n.strumLine)) return;

    var minClamp = Math.max(0.02, minHpValues[minHpIndex]);
    if (drainIndex == 0 && oppHealthBefore == null) {
        oppHealthBefore = health;
    } else if (drainIndex >= 2 && health >= minClamp) {
        oppDrainProtected = true;
    }

    if (drainIndex == 0) {
        if (oppHealthBefore != null && health < oppHealthBefore) health = oppHealthBefore;
    } else if (drainIndex >= 2 && !cheats.godMode) {
        var dVal = drainValues[drainIndex];
        if (dVal != null && dVal > 0.0) {
            var drainAmt = n.isSustainNote ? (dVal * 0.35) : dVal;
            if (health > minClamp) {
                health = Math.max(minClamp, health - drainAmt);
            } else if (oppDrainProtected && health < minClamp) {
                health = minClamp;
            }
        }
    }
    enforceMinHp();
    if (cheats.bassShake) bassShakeIntensity = n.isSustainNote ? 12.0 : 18.0;
}

function onPlayerMiss(event) {
    oppHealthBefore = null;
    oppDrainProtected = false;
    if (cheats.godMode) {
        health = maxHealth;
        if (event != null) event.cancel();
        return;
    }
    var minHp = minHpValues[minHpIndex];
    if (minHp > 0.0) {
        if (health < minHp) health = minHp;
    } else if (cheats.fcChallenge) {
        health = 0.0;
    }
}

function onGameOver(event) {
    if (cheats.godMode) {
        health = maxHealth;
        if (event != null) event.cancel();
        return;
    }
    var minHp = minHpValues[minHpIndex];
    if (minHp > 0.0) {
        if (health < minHp) health = minHp;
        if (event != null) event.cancel();
        return;
    }
    if (drainIndex == 0 && oppHealthBefore != null && oppHealthBefore > 0.0) {
        health = oppHealthBefore;
        oppHealthBefore = null;
        if (event != null) event.cancel();
        return;
    }
    if (drainIndex >= 2 && oppDrainProtected) {
        health = 0.02;
        oppDrainProtected = false;
        if (event != null) event.cancel();
        return;
    }

    hideDodgeWarning();
    hideIndieWarning();
    unfreezeIce();
    hideInkSplatters();
    if (menuOpen) closeMenuImmediateForTransition();
}

function destroy() {
    if (tmrRestorePause != null) tmrRestorePause.cancel();
    if (tmrResetLabel != null) tmrResetLabel.cancel();
    if (tmrPresetLabel != null) tmrPresetLabel.cancel();
    if (tmrChaosLabel != null) tmrChaosLabel.cancel();
    if (tmrSkipFwdLabel != null) tmrSkipFwdLabel.cancel();
    if (tmrSkipBackLabel != null) tmrSkipBackLabel.cancel();
    if (tmrHideDodge != null) tmrHideDodge.cancel();
    if (tmrHideIndie != null) tmrHideIndie.cancel();

    if (mousePt != null) {
        mousePt.put();
        mousePt = null;
    }

    if (uiReady) {
        if (menuOpen) {
            FlxG.mouse.visible = savedMouseVisible;
            if (strumLines != null) strumLines.active = true;
            setCharactersActive(true);
            canAccessDebugMenus = savedCanAccessDebug;
        }
        savePersistentSettings();
    }
}