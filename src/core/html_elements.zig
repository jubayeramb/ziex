//! Static knowledge about HTML elements used by `Validate.zig` to perform
//! semantic validation on the tree-sitter ZX tree.
//!
//! This mirrors the element data encoded in `fmt/html/Ast.zig` and
//! `fmt/html/Element.zig` (the SuperHTML-derived validator), but is kept
//! self-contained so it can be used from the `zx_core_lang` module without
//! pulling in the (currently unwired) HTML formatter cluster.
//!
//! All lookups are ASCII-case-insensitive, matching how HTML treats tag and
//! attribute names.

const std = @import("std");

const Set = std.StaticStringMapWithEql(
    void,
    std.static_string_map.eqlAsciiIgnoreCase,
);

/// Every valid, non-deprecated HTML element name recognized by the validator.
/// Ported from the `Kind` enum in `fmt/html/Ast.zig`.
pub const known_elements = Set.initComptime(.{
    .{ "a", {} },           .{ "abbr", {} },       .{ "address", {} },
    .{ "area", {} },        .{ "article", {} },    .{ "aside", {} },
    .{ "audio", {} },       .{ "b", {} },          .{ "base", {} },
    .{ "bdi", {} },         .{ "bdo", {} },        .{ "blockquote", {} },
    .{ "body", {} },        .{ "br", {} },         .{ "button", {} },
    .{ "canvas", {} },      .{ "caption", {} },    .{ "cite", {} },
    .{ "code", {} },        .{ "col", {} },        .{ "colgroup", {} },
    .{ "data", {} },        .{ "datalist", {} },   .{ "dd", {} },
    .{ "del", {} },         .{ "details", {} },    .{ "dfn", {} },
    .{ "dialog", {} },      .{ "div", {} },        .{ "dl", {} },
    .{ "dt", {} },          .{ "em", {} },         .{ "embed", {} },
    .{ "fencedframe", {} }, .{ "fieldset", {} },   .{ "figcaption", {} },
    .{ "figure", {} },      .{ "footer", {} },     .{ "form", {} },
    .{ "h1", {} },          .{ "h2", {} },         .{ "h3", {} },
    .{ "h4", {} },          .{ "h5", {} },         .{ "h6", {} },
    .{ "head", {} },        .{ "header", {} },     .{ "hgroup", {} },
    .{ "hr", {} },          .{ "html", {} },       .{ "i", {} },
    .{ "iframe", {} },      .{ "img", {} },        .{ "input", {} },
    .{ "ins", {} },         .{ "kbd", {} },        .{ "label", {} },
    .{ "legend", {} },      .{ "li", {} },         .{ "link", {} },
    .{ "main", {} },        .{ "map", {} },        .{ "math", {} },
    .{ "mark", {} },        .{ "menu", {} },       .{ "meta", {} },
    .{ "meter", {} },       .{ "nav", {} },        .{ "noscript", {} },
    .{ "object", {} },      .{ "ol", {} },         .{ "optgroup", {} },
    .{ "option", {} },      .{ "output", {} },     .{ "p", {} },
    .{ "picture", {} },     .{ "pre", {} },        .{ "progress", {} },
    .{ "q", {} },           .{ "rp", {} },         .{ "rt", {} },
    .{ "ruby", {} },        .{ "s", {} },          .{ "samp", {} },
    .{ "script", {} },      .{ "search", {} },     .{ "section", {} },
    .{ "select", {} },      .{ "selectedcontent", {} },
    .{ "slot", {} },        .{ "small", {} },      .{ "source", {} },
    .{ "span", {} },        .{ "strong", {} },     .{ "style", {} },
    .{ "sub", {} },         .{ "summary", {} },    .{ "sup", {} },
    .{ "svg", {} },         .{ "table", {} },      .{ "tbody", {} },
    .{ "td", {} },          .{ "template", {} },   .{ "textarea", {} },
    .{ "tfoot", {} },       .{ "th", {} },         .{ "thead", {} },
    .{ "time", {} },        .{ "title", {} },      .{ "tr", {} },
    .{ "track", {} },       .{ "u", {} },          .{ "ul", {} },
    .{ "var", {} },         .{ "video", {} },      .{ "wbr", {} },
});

/// Void elements: they have no content and no end tag. Ported from
/// `Kind.isVoid` in `fmt/html/Ast.zig`.
pub const void_elements = Set.initComptime(.{
    .{ "area", {} },  .{ "base", {} },  .{ "br", {} },    .{ "col", {} },
    .{ "embed", {} }, .{ "hr", {} },    .{ "img", {} },   .{ "input", {} },
    .{ "link", {} },  .{ "meta", {} },  .{ "source", {} }, .{ "track", {} },
    .{ "wbr", {} },
});

/// Deprecated/obsolete elements that are not supported. Ported from
/// `unsupported_names` in `fmt/html/Ast.zig`.
pub const deprecated_elements = Set.initComptime(.{
    .{ "applet", {} },   .{ "acronym", {} },  .{ "bgsound", {} },
    .{ "dir", {} },      .{ "frame", {} },    .{ "frameset", {} },
    .{ "noframes", {} }, .{ "isindex", {} },  .{ "keygen", {} },
    .{ "listing", {} },  .{ "menuitem", {} }, .{ "nextid", {} },
    .{ "noembed", {} },  .{ "param", {} },    .{ "plaintext", {} },
    .{ "rb", {} },       .{ "rtc", {} },      .{ "strike", {} },
    .{ "xmp", {} },      .{ "basefont", {} }, .{ "big", {} },
    .{ "blink", {} },    .{ "center", {} },   .{ "font", {} },
    .{ "marquee", {} },  .{ "multicol", {} }, .{ "nobr", {} },
    .{ "spacer", {} },   .{ "tt", {} },
});

/// Returns true when `name` is a recognized (non-deprecated) HTML element.
pub fn isKnown(name: []const u8) bool {
    return known_elements.has(name);
}

/// Returns true when `name` is a void HTML element (no end tag / no content).
pub fn isVoid(name: []const u8) bool {
    return void_elements.has(name);
}

/// Returns true when `name` is a deprecated/obsolete element.
pub fn isDeprecated(name: []const u8) bool {
    return deprecated_elements.has(name);
}

/// `<fragment>` is a ZX built-in element (equivalent to `<>...</>`) that
/// renders to nothing. It is not an HTML element and is not validated as one.
pub fn isFragment(name: []const u8) bool {
    return std.ascii.eqlIgnoreCase(name, "fragment");
}

/// HTML treats tag names that contain a hyphen as custom elements (web
/// components) which are always valid. Likewise, names starting with an
/// uppercase letter are ZX components, dotted names (`ns.Component`) are
/// namespaced components, and `<fragment>` is a ZX built-in. None of these
/// should be validated against the known HTML-element set.
pub fn isCustomOrComponent(name: []const u8) bool {
    if (name.len == 0) return false;
    if (std.ascii.isUpper(name[0])) return true; // ZX component
    if (std.mem.indexOfScalar(u8, name, '-') != null) return true; // custom element
    if (std.mem.indexOfScalar(u8, name, '.') != null) return true; // namespaced component
    if (isFragment(name)) return true; // ZX fragment built-in
    return false;
}
