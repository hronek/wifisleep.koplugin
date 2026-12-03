--[[--
Translations for the Wi-Fi Sleep plugin.

KOReader's own gettext catalogs do not contain the plugin's strings, so the plugin ships its own small table.
The language follows KOReader's language setting. English is the fallback.

To add a language, add a table keyed by its code (e.g. "de") with the same English msgids as keys.
--]]

local gettext = require("gettext")

local translations = {
    cs = {
        ["Wi-Fi Sleep"] = "Uspávání Wi-Fi",
        ["Turns Wi-Fi off shortly after the device goes to sleep and turns it back on after wake-up."] =
            "Krátce po uspání čtečky vypne Wi-Fi a po probuzení ji zase zapne.",
        ["Turn off Wi-Fi during sleep"] = "Vypínat Wi-Fi ve spánku",
        ["%1 seconds after the device goes to sleep, Wi-Fi is turned off, so it does not drain the battery while the device is asleep. The delay lets plugins that sync on sleep (e.g. Progress sync) finish first.\n\nIf you wake the device sooner, Wi-Fi stays on."] =
            "%1 sekund po uspání čtečky se vypne Wi-Fi, aby ve spánku nevybíjela baterii. Prodleva dá čas pluginům, které při uspání synchronizují (např. synchronizace pozice), aby to stihly dokončit.\n\nKdyž čtečku probudíš dřív, Wi-Fi zůstane zapnutá.",
        ["Turn it back on only if it was on"] = "Po probuzení zapnout, jen pokud byla zapnutá",
        ["After wake-up, Wi-Fi is turned back on only if it was on when the device went to sleep."] =
            "Po probuzení se Wi-Fi zapne jen tehdy, když byla zapnutá v okamžiku uspání.",
        ["Always turn it on after wake-up"] = "Po probuzení zapnout vždy",
        ["After every wake-up, Wi-Fi is turned on, even if it was off when the device went to sleep."] =
            "Po každém probuzení se Wi-Fi zapne, i když byla při uspání vypnutá.",
    },
}

local function currentLanguage()
    local lang = gettext.current_lang
    if type(lang) ~= "string" then
        return nil
    end
    -- "cs", "cs_CZ", "cs_CZ.UTF-8" -> "cs"
    return lang:match("^(%a+)")
end

local function translate(msgid)
    local lang = currentLanguage()
    local catalog = lang and translations[lang]
    local translated = catalog and catalog[msgid]
    if translated then
        return translated
    end
    return gettext(msgid)
end

return translate
