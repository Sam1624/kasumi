.pragma library

// Workspace icon packs. Glyph packs are Material Design Icons (nf-md-*) in
// the icon font, ten per pack; the others are numbers in the text font.
var glyphs = {
    // penguin cat dog fish rabbit owl bird turtle duck paw
    animals: [0xF0EC0, 0xF011B, 0xF0A43, 0xF023A, 0xF0907, 0xF03D2, 0xF15C6, 0xF0CD7, 0xF01E5, 0xF03E9],
    // web console code folder chat music gamepad image email cog
    apps: [0xF059F, 0xF018D, 0xF0169, 0xF024B, 0xF0B79, 0xF075A, 0xF0297, 0xF02E9, 0xF01EE, 0xF0493],
    // circles
    dots: [0xF0765, 0xF0765, 0xF0765, 0xF0765, 0xF0765, 0xF0765, 0xF0765, 0xF0765, 0xF0765, 0xF0765]
};

var packs = ["animals", "apps", "arabic", "roman", "japanese", "dots"];

// Japanese numerals need a CJK font of their own: left to fallback they come
// out in whichever CJK face fontconfig finds first, often a thin one
var cjkFamily = "Noto Sans CJK JP";

function isGlyph(pack) {
    return glyphs[pack] !== undefined;
}

// Packs whose icons can be put in another order
function reorderable(pack) {
    return pack === "animals" || pack === "apps";
}

function roman(n) {
    var map = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]];
    var out = "";
    for (var i = 0; i < map.length; i++)
        while (n >= map[i][0]) {
            out += map[i][1];
            n -= map[i][0];
        }
    return out;
}

function japanese(n) {
    var d = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"];
    if (n < 10)
        return d[n];
    if (n < 100)
        return (n >= 20 ? d[Math.floor(n / 10)] : "") + "十" + d[n % 10];
    return String(n);
}

// order: indices into the pack's glyphs, as saved in the settings
function label(pack, id, order) {
    if (pack === "arabic")
        return String(id);
    if (pack === "roman")
        return roman(id);
    if (pack === "japanese")
        return japanese(id);
    var list = glyphs[pack] || glyphs.animals;
    var i = (id - 1) % list.length;
    if (order && order.length === list.length)
        i = order[i];
    return String.fromCodePoint(list[i]);
}
