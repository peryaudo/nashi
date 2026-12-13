// SPDX-License-Identifier: Apache-2.0
// A2, L4, M1. Base storage is empty. Each primitive read offers just one UTF-16 unit.
import Foundation

final class TextStorage: NSMutableAttributedString {
    let backing = NSMutableAttributedString(string: "A💡Bc")

    override var string: String { backing.string }

    override func attributes(at location: Int, effectiveRange range: NSRangePointer?) -> [Key: Any] {
        range?.pointee = NSMakeRange(location, 1)
        return backing.attributes(at: location, effectiveRange: nil)
    }

    override func setAttributes(_ attrs: [Key: Any]?, range: NSRange) {
        backing.setAttributes(attrs, range: range)
    }

    override func replaceCharacters(in range: NSRange, with str: String) {
        backing.replaceCharacters(in: range, with: str)
    }
}

nonisolated(unsafe) var checks = 0
func check(_ holds: Bool, line: Int = #line) {
    checks += 1
    if !holds { print("failed at line \(line)") }
}

let text = TextStorage(string: "")
let style = NSAttributedString.Key("style")
let extra = NSAttributedString.Key("extra")
let whole = NSMakeRange(0, 5)
let tail = NSMakeRange(3, 2)
check(text.length == whole.length)
text.addAttribute(style, value: "a", range: whole)
check(text.backing.attribute(style, at: 4, effectiveRange: nil) as? String == "a")
text.addAttributes([extra: "b"], range: tail)
check(text.backing.attribute(extra, at: 3, effectiveRange: nil) as? String == "b")
var span = NSMakeRange(-1, -1)
check(text.attribute(style, at: 1, effectiveRange: &span) as? String == "a")
check(span == NSMakeRange(1, 1))
let attrs = text.attributes(at: 1, longestEffectiveRange: &span, in: whole)
check(attrs.count == 1 && attrs[style] as? String == "a")
check(span == NSMakeRange(0, 3))
check(text.attribute(style, at: 3, longestEffectiveRange: &span, in: whole) as? String == "a")
check(span == whole)

var parts: [NSRange] = []
text.enumerateAttributes(in: whole, options: .reverse) { _, range, _ in parts.append(range) }
check(parts == [tail, NSMakeRange(0, 3)])
parts = []
text.enumerateAttribute(style, in: whole) { _, range, _ in parts.append(range) }
check(parts == [whole])
parts = []
text.enumerateAttributes(in: tail, options: .longestEffectiveRangeNotRequired) { _, range, _ in parts.append(range) }
check(parts == [NSMakeRange(3, 1), NSMakeRange(4, 1)])

let copy = NSAttributedString(attributedString: text)
check(copy.isEqual(to: text.backing))
check(text.isEqual(to: copy) && copy.isEqual(to: text))
check(text.hash == copy.hash)
check(text.description == copy.description)
let piece = text.attributedSubstring(from: NSMakeRange(1, 3))
check(piece.string == "💡B" && piece.attribute(extra, at: 2, effectiveRange: nil) as? String == "b")

// M7. Both the source and destination keep their text and runs outside the base class.
let destination = TextStorage(string: "")
destination.replaceCharacters(in: NSMakeRange(1, 2), with: text)
let expected = NSMutableAttributedString(string: "AA💡BcBc")
expected.setAttributes([style: "a"], range: NSMakeRange(1, 3))
expected.setAttributes([style: "a", extra: "b"], range: NSMakeRange(4, 2))
check(destination.backing.isEqual(to: expected))

text.removeAttribute(extra, range: tail)
check(text.backing.isEqual(to: NSAttributedString(string: "A💡Bc", attributes: [style: "a"])))
check(!copy.isEqual(to: text) && !text.isEqual(to: copy))

let view = text.mutableString
check(view.length == 5 && view.character(at: 3) == 66)
var pair = [unichar](repeating: 0, count: 2)
view.getCharacters(&pair, range: NSMakeRange(1, 2))
check(pair == Array("💡".utf16))
let snapshot = view.copy(with: nil) as AnyObject
view.replaceCharacters(in: NSMakeRange(0, 3), with: "X")
check(text.backing.string == "XBc" && view.length == 3 && view.character(at: 0) == 88)
check(snapshot as? String == "A💡Bc")
print("checks: \(checks)")
