# SPDX-License-Identifier: Apache-2.0
"""The comparison rules of PROMPT.md §7.3: one golden document against one Linux result document.

The document format is described in tools/comparator/README.md. `compare_documents` returns a list
of human-readable differences; an empty list means the two documents agree under the rules.

Numbers are compared as exact decimals against the limits of the §7.3 table as they stand; no
limit is widened for the 6-decimal rounding of recorded values (§7.1). An integer matches only the
same integer in probe documents, so a tolerance never reaches a count or an index; the exceptions are
the pixel bytes of a JPEG (`jpeg_fields`, ADR-0303, ADR-0308) and app scenario label coordinates and
the x of what lies behind a text field's text (ADR-0275).
"""
import decimal
import json
import re
from decimal import Context, Decimal

FLOAT_TOLERANCE = Decimal("0.000001")
KINDS = ("value", "geometry", "color", "sample", "text", "snapshot")
PRIVATE = "<private>"
# What makes a node of an app's tree a text field: its class, or the searchField accessibility trait.
TEXT_FIELDS = frozenset(("UITextField", "UISearchTextField"))
SEARCH_FIELD_TRAIT = 1 << 10
GEOMETRY_KEYS = frozenset(("frame", "bounds", "position", "rootFrame"))
# Without a recorded scale one pixel is taken at 3x, the smallest pixel of any iOS device.
DEFAULT_SCALE = Decimal(3)
SCALES = (1, 2, 3)
SCHEMA = 1
SIZE_KEYS = frozenset(("width", "height", "size"))
MAX_DIFFS = 20
# A snapshot records a non-finite alpha as one of these strings (conformance/ProbeKit/README.md).
NONFINITE = {"NaN": float("nan"), "+Infinity": float("inf"), "-Infinity": float("-inf")}
# A finite Double is below 1.8e308 and a 64-bit integer has at most 20 digits, so no number
# ProbeKit writes comes near these bounds; a literal beyond them is never converted.
MAX_NUMBER_LENGTH = 64
MAX_EXPONENT = 400
# Arithmetic on anything larger than a document can hold stops with decimal.Overflow.
CONTEXT = Context(prec=60, Emax=999, Emin=-999, traps=[decimal.InvalidOperation, decimal.DivisionByZero, decimal.Overflow])


class SourceUnread(Exception):
    """What a probe's source does with its pictures could not be found out."""


class Malformed(Exception):
    """A document does not have the shape the comparator requires."""


def reject_constant(name):
    raise ValueError("%s is not a JSON number" % name)


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("an object states the key %s twice" % show(key))
        result[key] = value
    return result


def bounded(text):
    """Refuse a number literal by its spelling, before anything is computed from it."""
    if len(text) > MAX_NUMBER_LENGTH:
        raise ValueError("a number is spelled with more than %d characters" % MAX_NUMBER_LENGTH)
    exponent = text.lower().partition("e")[2]
    if exponent and abs(int(exponent)) > MAX_EXPONENT:
        raise ValueError("a number has an exponent beyond %d" % MAX_EXPONENT)
    return text


def loads(text):
    """Parse JSON keeping every number exact: integers as int, the rest as Decimal. A number
    outside the bounds of `bounded`, a NaN or Infinity literal, and an object that states a key
    twice are a ValueError, like any other unreadable document."""
    return json.loads(text, parse_int=lambda literal: int(bounded(literal)), parse_float=lambda literal: Decimal(bounded(literal)),
                      parse_constant=reject_constant, object_pairs_hook=unique_keys)


def absolute(tolerance):
    return ("abs", tolerance)


GENERIC = ("generic",)
COLOR = absolute(CONTEXT.divide(Decimal(1), Decimal(255)))
SAMPLE = absolute(CONTEXT.divide(Decimal(2), Decimal(255)))
TEXT_SIZE = absolute(Decimal("0.5"))
SYSTEM_FONT_SIZE = ("system-font-size",)
APP_LABEL_FRAME = ("app-label-frame",)

# The rounding of a JPEG decoder (§7.3, ADR-0303): 2 steps of a byte, 2/255 of a component.
JPEG_STEPS = 2
JPEG = absolute(CONTEXT.divide(Decimal(JPEG_STEPS), Decimal(255)))
# Which record fields hold decoded pixels (tools/comparator/README.md, "Pixels of a JPEG").
JPEG_PIXEL_KEY = re.compile(r"(?:image|thumbnail|partial|retained|complete)_(?:provider|drawn)"
                            r"|frame_[0-9]+_(?:provider|drawn)|image_rows|rows|factor_[0-9]+_rows")
# Probes that encode their own JPEG, so no literal shows it, and record it transcoded.
JPEG_TRANSCODES = "ImageIO/ImageDestination/jpeg_to_png_"
TRANSCODED_KEY = re.compile(r"frame_[0-9]+_(?:provider|drawn)")


# The one way a probe source may give a picture for its records to count: a JPEG, as base64.
JPEG_DATA = re.compile(rb'base64Encoded\s*:\s*"/9j/')
NUMBER = rb"(?:0[xX][0-9A-Fa-f]+|[0-9]+)"
# Every way such a source may get another picture or other pixels. One of these anywhere in it, and
# no field counts, since a record does not say which picture it comes from.
OTHER_PICTURE_SOURCES = tuple(re.compile(pattern) for pattern in (
    rb"base64Encoded\s*:(?!\s*\"/9j/)",                                # other base64 data, or a variable
    rb'"(?:iVBORw0KG|R0lGOD|UklGR|SUkqA|TU0AK|Qk)[A-Za-z0-9+/=]{6}',    # a picture's base64 kept aside
    NUMBER + rb"(?:\s*,\s*" + NUMBER + rb"){11}",                         # a picture or pixels as numbers
    rb"\.\s*utf8\b",                                                     # a picture as text
    rb"\bmakeImage\b|\bbitsPerPixel\s*:|DataProvider(?:Source)?\s*[(:]", # an image from the probe's pixels
    rb"UIGraphics|ImageRenderer|CIImage|CIContext",
    rb"\.\s*(?:fill|fillEllipse|fillPath|stroke|strokePath|strokeEllipse|drawPath|drawLinearGradient"
    rb"|drawRadialGradient|clear)\s*\(",                                  # a drawing of the probe's own
    rb"\bnamed\s*:|systemName|contentsOf|\bBundle\b",                      # a picture from elsewhere
))


def jpeg_fields(probe_id, source):
    """The test of a record key for "holds pixels decoded from a JPEG" in this probe, whose
    source is `source` (bytes). What the source does with the key's value decides (tools/jpeg-flow);
    for a key that no record of the source gives there, `literal_jpeg_fields` does. The source is
    read only when a key is asked about; `SourceUnread` says it could not be."""
    literal = literal_jpeg_fields(probe_id, source)

    def loose(key):
        # Imported when asked: the comparison itself stands without the reader of sources.
        import jpeg_flow
        try:
            held = jpeg_flow.holds(source, key)
        except jpeg_flow.Failed as error:
            raise SourceUnread(str(error))
        return literal(key) if held is None else held

    return loose


def literal_jpeg_fields(probe_id, source):
    """The same by the source's pictures alone: only a source whose every picture is a base64 JPEG
    has such keys; one that could hold a picture from anywhere else has none."""
    if probe_id.startswith(JPEG_TRANSCODES):
        pattern = TRANSCODED_KEY
    elif JPEG_DATA.search(source) and not any(other.search(source) for other in OTHER_PICTURE_SOURCES):
        pattern = JPEG_PIXEL_KEY
    else:
        return lambda key: False
    return lambda key: pattern.fullmatch(key) is not None


def is_number(value):
    return type(value) in (int, Decimal)


def numbers_match(golden, actual, rule):
    if rule is APP_LABEL_FRAME:
        golden, actual = Decimal(golden), Decimal(actual)
        rule = SYSTEM_FONT_SIZE
    if rule is JPEG and type(golden) is type(actual) is int and 0 <= golden <= 255 and 0 <= actual <= 255:
        return abs(golden - actual) <= JPEG_STEPS
    if type(golden) is int or type(actual) is int:
        return type(golden) is type(actual) and golden == actual
    if not (golden.is_finite() and actual.is_finite()):
        return False
    difference = abs(CONTEXT.subtract(golden, actual))
    if rule is GENERIC:
        return difference <= FLOAT_TOLERANCE or difference <= CONTEXT.multiply(FLOAT_TOLERANCE, abs(golden))
    if rule is SYSTEM_FONT_SIZE:
        return difference <= max(CONTEXT.multiply(Decimal("0.05"), abs(golden)), Decimal(2))
    return difference <= rule[1]


def show(value):
    if type(value) is Decimal:
        return format(value, "f") if abs(value.adjusted()) <= 40 else str(value)
    text = json.dumps(value, default=str, ensure_ascii=False, sort_keys=True)
    return text if len(text) <= 120 else text[:117] + "..."


def type_name(value):
    if value is None:
        return "null"
    if type(value) is bool:
        return "boolean"
    if is_number(value):
        return "number"
    return {str: "string", list: "array", dict: "object"}.get(type(value), type(value).__name__)


def walk(golden, actual, path, out, rule=GENERIC, key_rule=None, path_rules=None):
    """Structural comparison. `rule` applies to every number at or below this point; while it is
    GENERIC, `key_rule(key)` may select a tolerance for everything stored under an object key.
    `path_rules` overrides the rule at individual fields of an app label."""
    if is_number(golden) and is_number(actual):
        if not numbers_match(golden, actual, rule):
            out.append("%s: expected %s, got %s" % (path, show(golden), show(actual)))
        return
    if type(golden) is float or type(actual) is float:
        out.append("%s: a binary float is not a comparable number; documents are read with compare.loads" % path)
        return
    if type(golden) is not type(actual):
        out.append("%s: expected %s %s, got %s %s" % (path, type_name(golden), show(golden), type_name(actual), show(actual)))
        return
    if type(golden) is dict:
        for key in sorted(set(golden) - set(actual)):
            out.append("%s: key %s is missing" % (path, show(key)))
        for key in sorted(set(actual) - set(golden)):
            out.append("%s: unexpected key %s" % (path, show(key)))
        for key in sorted(set(golden) & set(actual)):
            below = rule
            if rule is GENERIC and key_rule is not None:
                below = key_rule(key) or GENERIC
            child_rules = path_rules.get(key) if path_rules else None
            if type(child_rules) is tuple:
                below, child_rules = child_rules, None
            walk(golden[key], actual[key], "%s.%s" % (path, key), out, below, key_rule, child_rules)
        return
    if type(golden) is list:
        if len(golden) != len(actual):
            out.append("%s: expected %d elements, got %d" % (path, len(golden), len(actual)))
            return
        for index, (g, a) in enumerate(zip(golden, actual)):
            walk(g, a, "%s[%d]" % (path, index), out, rule, key_rule)
        return
    if golden != actual:
        out.append("%s: expected %s, got %s" % (path, show(golden), show(actual)))


def scale_of(record, side):
    if "scale" not in record:
        return DEFAULT_SCALE
    scale = record["scale"]
    if not is_number(scale) or scale not in SCALES:
        raise Malformed("%s: the \"scale\" of a %s record must be 1, 2, or 3" % (side, record.get("kind")))
    return Decimal(scale)


def snapshot_key_rule(pixel):
    def rule(key):
        if key in GEOMETRY_KEYS:
            return pixel
        if key == "color" or key.endswith("Color"):
            return COLOR
        return None
    return rule


def check_node(node, side):
    if type(node) is not dict or type(node.get("class")) is not str:
        raise Malformed("%s: a snapshot node must be an object with a string \"class\"" % side)
    if type(node.get("children", [])) is not list:
        raise Malformed("%s: \"children\" of a snapshot node must be an array" % side)


def show_through(shown, node, side):
    """`shown` times what a view lets through of what lies beneath it: its alpha, 0 if hidden.
    The result is a Decimal, or a float once a factor is not finite."""
    hidden, alpha = node.get("isHidden"), node.get("alpha")
    if type(hidden) is not bool or not (is_number(alpha) or type(alpha) is str and alpha in NONFINITE):
        raise Malformed("%s: a <private> node of an app's tree needs \"isHidden\" and \"alpha\"" % side)
    factor = 0 if hidden else NONFINITE[alpha] if type(alpha) is str else alpha
    if type(shown) is float or type(factor) is float:
        return float(shown) * float(factor)
    return CONTEXT.multiply(shown, factor)


def product_name(shown):
    if type(shown) is not float:
        short = CONTEXT.normalize(Decimal(shown))
        return show(short if short.as_tuple().exponent < 0 else short.quantize(Decimal("0.1"), context=CONTEXT))
    return next(name for name, value in NONFINITE.items() if str(value) == str(shown))


def left_edge(node):
    frame = node.get("rootFrame")
    return Decimal(frame[0]) if type(frame) is list and len(frame) == 4 and is_number(frame[0]) else None


def field_below(node, field):
    """What the children of `node` in an app's tree know of the text field over them: None, or its
    text, where that text starts, and whether they are the field's own children. The text starts at
    the left edge of the field's child that holds a node, or of the field for a child of it."""
    entry = node.get("accessibility")
    entry = entry if type(entry) is dict else {}
    traits = entry.get("traits")
    if node["class"] in TEXT_FIELDS or type(traits) is int and traits & SEARCH_FIELD_TRAIT:
        text, start = entry.get("value"), left_edge(node)
        # An empty field may give its placeholder as both label and value.
        if type(text) is not str or not text or text == entry.get("label") or start is None:
            return None
        return text, start, True
    if field is not None and field[2]:
        start = left_edge(node)
        return None if start is None else (field[0], start, False)
    return field


def effective(nodes, side, app_tree, hoisted=False, shown=Decimal(1), field=None):
    """The public nodes of a child list. A <private> node is replaced by its own effective
    children, which are marked as hoisted: their frames are compared in the common coordinate
    system defined by ProbeKit's schema. In an app's tree each node also carries the product
    of `show_through` over the <private> nodes dropped above it, and what `field_below` gave for
    the nodes above it."""
    result = []
    for node in nodes:
        check_node(node, side)
        if node["class"] == PRIVATE:
            below = show_through(shown, node, side) if app_tree else shown
            result.extend(effective(node.get("children", []), side, app_tree, True, below,
                                    field_below(node, field) if app_tree else None))
        else:
            result.append((node, hoisted, shown, field))
    return result


def node_fields(node, hoisted, all_frames=False):
    fields = {k: v for k, v in node.items() if k != "children"}
    if hoisted:
        if not all_frames:
            fields.pop("frame", None)
        if type(fields.get("layer")) is dict:
            fields["layer"] = {k: v for k, v in fields["layer"].items() if k != "position"}
    elif not all_frames:
        fields.pop("rootFrame", None)
    return fields


def behind_text(golden, actual, fields):
    """`actual` with the golden x in its rootFrame, if both nodes lie below a text field with the
    same text and the two x differ by no more than the text's width may (ADR-0275)."""
    g_field, a_field = fields
    if g_field is None or a_field is None or g_field[0] != a_field[0]:
        return actual
    g, a = left_edge(golden), left_edge(actual)
    if g is None or a is None or not numbers_match(*(CONTEXT.subtract(x, g_field[1]) for x in (g, a)),
                                                   SYSTEM_FONT_SIZE):
        return actual
    return dict(actual, rootFrame=[golden["rootFrame"][0], *actual["rootFrame"][1:]])


def compare_nodes(golden, actual, path, out, key_rule, app_tree, name_class=False):
    """Lists of unequal length stop with no node compared. An app's tree instead compares the
    leading nodes whose classes agree, and does so too for child lists of equal length whose class
    sequences differ. Equal-length root lists are compared pair by pair."""
    classes = [[n["class"] for n, *_ in nodes] for nodes in (golden, actual)]
    if len(golden) != len(actual) or (app_tree and path.endswith(".children") and classes[0] != classes[1]):
        difference = "%s: expected nodes %s, got %s" % (path, show(classes[0]), show(classes[1]))
        if not app_tree:
            out.append(difference)
            return
        front = next((i for i, (g, a) in enumerate(zip(*classes)) if g != a), min(map(len, classes)))
        pair = [show(names[front]) if front < len(names) else "no node" for names in classes]
        out.append("%s; first differing at [%d]: expected %s, got %s" % (difference, front, *pair))
        golden, actual = golden[:front], actual[:front]
    for index, ((g, g_hoisted, g_shown, g_field), (a, a_hoisted, a_shown, a_field)) in enumerate(zip(golden, actual)):
        here = "%s[%d]" % (path, index)
        hoisted = g_hoisted or a_hoisted
        if hoisted and "rootFrame" not in g:
            raise Malformed("golden: %s lies beneath a <private> node and needs \"rootFrame\"" % here)
        label = app_tree and g["class"] == a["class"] == "UILabel" and "text" in g and "text" in a
        path_rules = None
        if label:
            here += " UILabel"
            path_rules = {field: APP_LABEL_FRAME for field in ("frame", "bounds", "rootFrame")}
            path_rules["accessibility"] = {"frame": APP_LABEL_FRAME}
            path_rules["layer"] = {"bounds": APP_LABEL_FRAME}
            path_rules["text"] = {"pointSize": absolute(Decimal(0))}
        elif name_class:
            here += " " + g["class"]
        products = (g_shown, a_shown)
        if not (product_name(g_shown) == product_name(a_shown) if float in map(type, products)
                else numbers_match(g_shown, a_shown, GENERIC)):
            out.append("%s: %s shows through its <private> views: expected alpha %s, got %s"
                       % (here, g["class"], *map(product_name, products)))
        g_fields, a_fields = node_fields(g, hoisted, label), node_fields(a, hoisted, label)
        if hoisted and not label:
            a_fields = behind_text(g_fields, a_fields, (g_field, a_field))
        walk(g_fields, a_fields, here, out, GENERIC, key_rule, path_rules)
        below = [field_below(n, f) if app_tree else None for n, f in ((g, g_field), (a, a_field))]
        compare_nodes(effective(g.get("children", []), "golden", app_tree, field=below[0]),
                      effective(a.get("children", []), "result", app_tree, field=below[1]),
                      here + ".children", out, key_rule, app_tree, name_class)


def compare_snapshot(golden, actual, path, out, pixel, *, app_tree=False, name_class=False):
    """Appends every difference to `out`. `app_tree` selects the rules of an app's tree
    (tools/comparator/README.md), which a probe snapshot does not have. `name_class` puts the class
    of each compared node into the path of its differences."""
    roots = []
    for value, side in ((golden, "golden"), (actual, "result")):
        roots.append(effective(value if type(value) is list else [value], side, app_tree))
    compare_nodes(roots[0], roots[1], path, out, snapshot_key_rule(pixel), app_tree, name_class)


def text_lines(value, side):
    if type(value) is not dict or type(value.get("lines")) is not list:
        raise Malformed("%s: a text record needs an object with an array \"lines\"" % side)
    return value["lines"]


def compare_text(golden, actual, path, out, system_font):
    g_lines, a_lines = text_lines(golden, "golden"), text_lines(actual, "result")
    if not system_font:
        walk(golden, actual, path, out, GENERIC, lambda key: TEXT_SIZE if key in SIZE_KEYS else None)
        return
    if len(g_lines) != len(a_lines):
        out.append("%s.lines: expected %d lines, got %d" % (path, len(g_lines), len(a_lines)))
    rest = [{k: v for k, v in value.items() if k != "lines"} for value in (golden, actual)]
    walk(rest[0], rest[1], path, out, GENERIC, lambda key: SYSTEM_FONT_SIZE if key in SIZE_KEYS else None)


def check_schema(document, side):
    if type(document) is not dict or type(document.get("schema")) is not int or document["schema"] != SCHEMA:
        raise Malformed("%s: the document needs \"schema\": %d, the only format the comparator knows" % (side, SCHEMA))


def records_of(document, side):
    if type(document) is not dict or type(document.get("records")) is not list:
        raise Malformed("%s: the document needs an array \"records\"" % side)
    check_schema(document, side)
    keys = set()
    for record in document["records"]:
        if type(record) is not dict or type(record.get("key")) is not str or not record["key"] or "value" not in record:
            raise Malformed("%s: every record needs a non-empty string \"key\" and a \"value\"" % side)
        if record["key"] in keys:
            raise Malformed("%s: the key %s is recorded twice" % (side, show(record["key"])))
        keys.add(record["key"])
        if type(record.get("kind", "value")) is not str or record.get("kind", "value") not in KINDS:
            raise Malformed("%s: record %s has the unknown kind %s" % (side, show(record["key"]), show(record.get("kind"))))
    return document["records"]


def golden_records(document):
    """The records of a golden, which must hold at least one."""
    records = records_of(document, "golden")
    if not records:
        raise Malformed("golden: it holds no records, so nothing would be compared")
    return records


def compare_record(golden, actual, path, out, system_font, jpeg):
    kind = golden.get("kind", "value")
    if kind != actual.get("kind", "value"):
        out.append("%s: expected a %s record, got a %s record" % (path, kind, actual.get("kind", "value")))
        return
    envelope = [{k: v for k, v in record.items() if k not in ("value", "kind")} for record in (golden, actual)]
    walk(envelope[0], envelope[1], path, out)
    g, a, value_path = golden["value"], actual["value"], path + ".value"
    found = []
    compare_value(golden, g, a, kind, value_path, found, system_font)
    # The tolerance of a JPEG widens those rules, so only a difference asks what the key holds.
    if found and jpeg and kind in ("value", "color", "sample") and jpeg(golden["key"]):
        found = []
        walk(g, a, value_path, found, JPEG)
    out.extend(found)


def compare_value(golden, g, a, kind, value_path, out, system_font):
    if kind == "value":
        walk(g, a, value_path, out)
    elif kind == "color":
        walk(g, a, value_path, out, COLOR)
    elif kind == "sample":
        walk(g, a, value_path, out, SAMPLE)
    elif kind == "text":
        compare_text(g, a, value_path, out, system_font)
    else:
        pixel = absolute(CONTEXT.divide(Decimal(1), scale_of(golden, "golden")))
        if kind == "geometry":
            walk(g, a, value_path, out, pixel)
        else:
            compare_snapshot(g, a, value_path, out, pixel)


def compare_documents(golden, actual, system_font=False, jpeg=None):
    """Differences between a golden and a result document; [] means PASS. `system_font` selects
    the looser text-measurement rule for probes under <Module>/SystemFont/; `jpeg` is what
    `jpeg_fields` gave for the probe, and without it no field has the JPEG tolerance."""
    out = []
    try:
        g_records, a_records = golden_records(golden), records_of(actual, "result")
        if [r["key"] for r in g_records] != [r["key"] for r in a_records]:
            out.append("records: expected keys %s, got %s" % (show([r["key"] for r in g_records]), show([r["key"] for r in a_records])))
            return out
        for index, (g, a) in enumerate(zip(g_records, a_records)):
            compare_record(g, a, "records[%d] %s" % (index, show(g["key"])), out, system_font, jpeg)
    except Malformed as error:
        out.append("malformed %s" % error)
    except decimal.DecimalException as error:
        out.append("malformed document: a number is outside the comparable range (%s)" % type(error).__name__)
    except RecursionError:
        out.append("malformed document: nesting is too deep to compare")
    return out[:MAX_DIFFS]
