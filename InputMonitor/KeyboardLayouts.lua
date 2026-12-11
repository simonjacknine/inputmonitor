local _, addon = ...

-- Base legends follow the Windows layouts. IME input is shown as physical keys.
-- https://learn.microsoft.com/en-us/globalization/windows-keyboard-layouts
local numbers = "` 1 2 3 4 5 6 7 8 9 0 - ="
local upper = "Q W E R T Y U I O P [ ]"
local home = "A S D F G H J K L ; '"
local lower = "Z X C V B N M , . /"
local layouts, order = {}, {}

local function add(id, label, first, top, middle, bottom, extra, iso, aliases, form)
    order[#order + 1] = id
    layouts[id] = {
        label = label, first = first or numbers, top = top or upper, home = middle or home,
        bottom = bottom or lower, extra = extra or "\\", isoKey = iso,
        aliases = aliases, form = form,
    }
end

add("gb", "GB · United Kingdom", nil, nil, nil, nil, "#", "\\",
    { ['"'] = "2", ["£"] = "3", ["@"] = "'" })
add("it", "IT · Italiano", "\\ 1 2 3 4 5 6 7 8 9 0 ' Ì",
    "Q W E R T Y U I O P È +", "A S D F G H J K L Ò À", "Z X C V B N M , . -", "Ù", "<",
    { ["ì"] = "Ì", ["è"] = "È", ["é"] = "È", ["ò"] = "Ò", ["à"] = "À", ["ù"] = "Ù" })
add("pt", "PT · Português", "\\ 1 2 3 4 5 6 7 8 9 0 ' «",
    "Q W E R T Y U I O P + ´", "A S D F G H J K L Ç º", "Z X C V B N M , . -", "~", "<",
    { ["ç"] = "Ç", ["»"] = "«", ["^"] = "~" })
add("br", "BR · Português ABNT2", "' 1 2 3 4 5 6 7 8 9 0 - =",
    "Q W E R T Y U I O P ´ [", "A S D F G H J K L Ç ~", "Z X C V B N M , . ; /", "]", "\\",
    { ["ç"] = "Ç", ["\\"] = "OEM_102", ABNT_C1 = "/", ABNT_C2 = "NUMPADPERIOD" })
add("ca", "CA · Français canadien", "# 1 2 3 4 5 6 7 8 9 0 - =",
    "Q W E R T Y U I O P ^ ¸", "A S D F G H J K L ; `", "Z X C V B N M , . É", "<", "«",
    { ["é"] = "É", ["»"] = "OEM_102", [">"] = "<" })
add("pl", "PL · Polski programisty", nil, nil, nil, nil, nil, nil,
    { ["ą"] = "A", ["Ą"] = "A", ["ć"] = "C", ["Ć"] = "C", ["ę"] = "E", ["Ę"] = "E",
        ["ł"] = "L", ["Ł"] = "L", ["ń"] = "N", ["Ń"] = "N", ["ó"] = "O", ["Ó"] = "O",
        ["ś"] = "S", ["Ś"] = "S", ["ź"] = "X", ["Ź"] = "X", ["ż"] = "Z", ["Ż"] = "Z" }, "ansi")
add("nl", "NL · Nederlands", "@ 1 2 3 4 5 6 7 8 9 0 / °",
    "Q W E R T Y U I O P ¨ *", "A S D F G H J K L + ´", "Z X C V B N M , . -", "<", "]")
add("se", "SE · Svenska", "§ 1 2 3 4 5 6 7 8 9 0 + ´",
    "Q W E R T Y U I O P Å ¨", "A S D F G H J K L Ö Ä", "Z X C V B N M , . -", "'", "<",
    { ["å"] = "Å", ["ö"] = "Ö", ["ä"] = "Ä" })
add("no", "NO · Norsk", "| 1 2 3 4 5 6 7 8 9 0 + \\",
    "Q W E R T Y U I O P Å ¨", "A S D F G H J K L Ø Æ", "Z X C V B N M , . -", "'", "<",
    { ["å"] = "Å", ["ø"] = "Ø", ["æ"] = "Æ" })
add("dk", "DK · Dansk", "½ 1 2 3 4 5 6 7 8 9 0 + ´",
    "Q W E R T Y U I O P Å ¨", "A S D F G H J K L Æ Ø", "Z X C V B N M , . -", "'", "<",
    { ["å"] = "Å", ["æ"] = "Æ", ["ø"] = "Ø" })
add("cz", "CZ · Čeština QWERTZ", "; + Ě Š Č Ř Ž Ý Á Í É = ´",
    "Q W E R T Z U I O P Ú )", "A S D F G H J K L Ů §", "Y X C V B N M , . -", "¨", "\\",
    { ["ě"] = "Ě", ["š"] = "Š", ["č"] = "Č", ["ř"] = "Ř", ["ž"] = "Ž", ["ý"] = "Ý",
        ["á"] = "Á", ["í"] = "Í", ["é"] = "É", ["ú"] = "Ú", ["ů"] = "Ů" }, "czech")
add("tr", "TR · Türkçe Q", "\" 1 2 3 4 5 6 7 8 9 0 * -",
    "Q W E R T Y U I O P Ğ Ü", "A S D F G H J K L Ş İ", "Z X C V B N M Ö Ç .", ",", "<",
    { ["ğ"] = "Ğ", ["ü"] = "Ü", ["ş"] = "Ş", ["i"] = "İ", ["ı"] = "I", ["ö"] = "Ö", ["ç"] = "Ç" })
add("gr", "GR · Ελληνικά", nil, "; ς Ε Ρ Τ Υ Θ Ι Ο Π [ ]",
    "Α Σ Δ Φ Γ Η Ξ Κ Λ ΄ '", "Ζ Χ Ψ Ω Β Ν Μ , . /", "\\", "<",
    { Q = ";", [";"] = "΄", SEMICOLON = "΄",
        ["ε"] = "Ε", ["ρ"] = "Ρ", ["τ"] = "Τ", ["υ"] = "Υ", ["θ"] = "Θ", ["ι"] = "Ι",
        ["ο"] = "Ο", ["π"] = "Π", ["α"] = "Α", ["σ"] = "Σ", ["δ"] = "Δ", ["φ"] = "Φ",
        ["γ"] = "Γ", ["η"] = "Η", ["ξ"] = "Ξ", ["κ"] = "Κ", ["λ"] = "Λ", ["ζ"] = "Ζ",
        ["χ"] = "Χ", ["ψ"] = "Ψ", ["ω"] = "Ω", ["β"] = "Β", ["ν"] = "Ν", ["μ"] = "Μ" }, "dual")
add("ua", "UA · Українська", "' 1 2 3 4 5 6 7 8 9 0 - =",
    "Й Ц У К Е Н Г Ш Щ З Х Ї", "Ф І В А П Р О Л Д Ж Є", "Я Ч С М И Т Ь Б Ю .", "\\", "Ґ", nil, "dual")
add("ru", "RU · Русская", "Ё 1 2 3 4 5 6 7 8 9 0 - =",
    "Й Ц У К Е Н Г Ш Щ З Х Ъ", "Ф Ы В А П Р О Л Д Ж Э", "Я Ч С М И Т Ь Б Ю .", "\\", "\\", nil, "dual")
add("jp", "JP · 日本語 JIS", "半全 1 2 3 4 5 6 7 8 9 0 - ^ ¥",
    "Q W E R T Y U I O P @ [", "A S D F G H J K L ; :", "Z X C V B N M , . / \\", "]", nil,
    { KANJI = "半全", ZENKAKUHANKAKU = "半全", MUHENKAN = "NONCONVERT", HENKAN = "CONVERT", HIRAGANA = "KANA" }, "jis")
add("kr", "KR · 한국어 2-set", nil, "ㅂ ㅈ ㄷ ㄱ ㅅ ㅛ ㅕ ㅑ ㅐ ㅔ [ ]",
    "ㅁ ㄴ ㅇ ㄹ ㅎ ㅗ ㅓ ㅏ ㅣ ; '", "ㅋ ㅌ ㅊ ㅍ ㅠ ㅜ ㅡ , . /", nil, nil,
    { ["ㅃ"] = "ㅂ", ["ㅉ"] = "ㅈ", ["ㄸ"] = "ㄷ", ["ㄲ"] = "ㄱ", ["ㅆ"] = "ㅅ",
        ["ㅒ"] = "ㅐ", ["ㅖ"] = "ㅔ" }, "hangul")
add("in", "IN · हिन्दी InScript", "` 1 2 3 4 5 6 7 8 9 0 - ृ",
    "ौ ै ा ी ू ब ह ग द ज ड ़", "ो े ् ि ु प र क त च ट", "ॆ ं म न व ल स , . य", "ॉ", "<", nil, "dual")
add("cn", "CN · 简体中文 Pinyin", nil, nil, nil, nil, nil, nil, nil, "ansi")
add("mx", "MX · Español latinoamericano", "| 1 2 3 4 5 6 7 8 9 0 ' ¿",
    "Q W E R T Y U I O P ´ +", "A S D F G H J K L Ñ {", "Z X C V B N M , . -", "}", "<",
    { ["ñ"] = "Ñ", ["¡"] = "¿" })

local windowsOEM = {
    gb = "; / ' [ OEM_102 ] # `",
    it = "È Ù Ò ' \\ Ì À",
    pt = "´ ~ Ç ' \\ « º",
    br = "Ç ; ' ´ ] [ ~",
    ca = "; É ` ^ < ¸ #",
    pl = "; / ` [ \\ ] '",
    nl = "* ° ´ / < ¨ @",
    se = "¨ ' Ö ´ § Å Ä",
    no = "¨ ' Ø \\ | Å Æ",
    dk = "¨ ' Æ ´ ½ Å Ø",
    cz = "Ů ´ ; Ú ¨ ) §",
    tr = "Ş Ö \" Ğ Ç Ü İ *",
    gr = "΄ / ` [ \\ ] '",
    ua = "Ж . ' Х \\ Ї Є",
    ru = "Ж . Ё Х \\ Ъ Э",
    ["in"] = "च य ` ड ॉ ़ ट",
    mx = "´ } Ñ ' | ¿ {",
}
-- Windows OEM_1 through OEM_8 can refer to different keycaps in each country.
for id, keys in pairs(windowsOEM) do
    local preset = layouts[id]
    preset.aliases = preset.aliases or {}
    local index = 0
    for key in keys:gmatch("%S+") do
        index = index + 1
        preset.aliases["OEM_" .. index] = key
    end
end
layouts.kr.aliases.RALT, layouts.kr.aliases.RCTRL = "HANGUL", "HANJA"

local cyrillicCases = "Ёё Йй Цц Уу Кк Ее Нн Гг Шш Щщ Зз Хх Ъъ Її Фф Ыы Іі Вв Аа Пп Рр Оо Лл Дд Жж Ээ Єє Яя Чч Сс Мм Ии Тт Ьь Бб Юю Ґґ"
for pair in cyrillicCases:gmatch("%S+") do
    local upperChar, lowerChar = pair:sub(1, 2), pair:sub(3)
    for _, id in ipairs({ "ru", "ua" }) do
        local preset = layouts[id]
        preset.aliases = preset.aliases or {}
        preset.aliases[lowerChar] = upperChar
    end
end

addon.CountryKeyboards, addon.CountryKeyboardOrder = layouts, order
