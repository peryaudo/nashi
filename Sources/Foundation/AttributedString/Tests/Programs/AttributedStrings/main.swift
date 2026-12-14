// SPDX-License-Identifier: Apache-2.0
// Reentrant reads, reverse enumeration and stored attribute identity (E4, M9, Q1, P1).
import Foundation

if CommandLine.arguments.dropFirst().first == "range-overflow" {
    _ = Range(NSRange(location: 2, length: Int.max), in: AttributedString("a😀b"))
    print("range conversion returned")
    exit(0)
}

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, line: Int = #line) {
    checks += 1
    if !holds { print("failed at line \(line)") }
}

final class Value: NSObject {
    weak var owner: NSAttributedString?
    var observations: [NSRange] = []

    override func isEqual(_ object: Any?) -> Bool {
        var range = NSMakeRange(-1, -1)
        _ = owner?.attributes(at: 0, effectiveRange: &range)
        observations.append(range)
        return self === (object as AnyObject?)
    }
}

let key = NSAttributedString.Key("style")
let left = Value(), right = Value()
let text = NSMutableAttributedString(string: "ab", attributes: [key: left])
left.owner = text
right.owner = text
text.addAttribute(key, value: right, range: NSMakeRange(1, 1))
check(Set(left.observations + right.observations) == [NSMakeRange(0, 2)])
check(text.attribute(key, at: 0, effectiveRange: nil) as AnyObject? === left)
check(text.attribute(key, at: 1, effectiveRange: nil) as AnyObject? === right)

let view = text.mutableString
let other = text.mutableString
view.insert("xy", at: 1)
check(other.length == 4 && other.character(at: 2) == 121)
check(text.string == "axyb")
var seen: [NSRange] = []
text.enumerateAttributes(in: NSMakeRange(0, text.length), options: .reverse) { _, part, _ in
    seen.append(part)
    other.deleteCharacters(in: part)
}
check(seen == [NSMakeRange(3, 1), NSMakeRange(0, 3)])
check(text.length == 0 && view.length == 0)

struct Mark { let number: Int }

let original = NSAttributedString(string: "abc", attributes: [key: Mark(number: 7)])
let edited = original.mutableCopy() as! NSMutableAttributedString
check(edited.isEqual(to: original))
check(original.isEqual(to: NSAttributedString(attributedString: original)))
check((edited.copy() as! NSAttributedString).isEqual(to: edited))
check(!original.isEqual(to: NSAttributedString(string: "abc", attributes: [key: Mark(number: 8)])))

let extra = NSAttributedString.Key("extra")
let middle = NSMakeRange(1, 1)
let whole = NSMakeRange(0, 3)
edited.addAttribute(extra, value: 1, range: middle)
var span = NSMakeRange(-1, -1)
let value = edited.attribute(key, at: 1, longestEffectiveRange: &span, in: whole)
check((value as? Mark)?.number == 7 && span == whole)
seen = []
edited.enumerateAttribute(key, in: whole) { _, part, _ in seen.append(part) }
check(seen == [whole])
edited.removeAttribute(extra, range: middle)
span = NSMakeRange(-1, -1)
let attributes = edited.attributes(at: 1, effectiveRange: &span)
check((attributes[key] as? Mark)?.number == 7 && span == whole)
check(edited.isEqual(to: original))

// M4, L2, E3. A single addition can cross several existing runs.
let split = NSMutableAttributedString(string: "abc")
split.addAttribute(extra, value: 1, range: middle)
split.addAttribute(key, value: Mark(number: 9), range: whole)
span = NSMakeRange(-1, -1)
let added = split.attribute(key, at: 1, longestEffectiveRange: &span, in: whole)
check((added as? Mark)?.number == 9 && span == whole)
check(split.isEqual(to: split.copy() as! NSAttributedString))
seen = []
split.enumerateAttribute(key, in: whole) { _, part, _ in seen.append(part) }
check(seen == [whole])
split.removeAttribute(extra, range: middle)
seen = []
split.enumerateAttributes(in: whole) { _, part, _ in seen.append(part) }
check(seen == [whole])

// A range can hold a surrogate that Swift's String view replaces.
final class ArchiveTextRecorder: NSCoder {
    override var allowsKeyedCoding: Bool { true }
    var text: NSString?

    override func encode(_ object: Any?, forKey key: String) {
        if key == "NSString" { text = object as? NSString }
    }
}

func recordedArchiveText(_ value: NSAttributedString) -> [UInt16]? {
    let coder = ArchiveTextRecorder()
    value.encode(with: coder)
    return coder.text.map { text in (0..<text.length).map { text.character(at: $0) } }
}

let half = NSAttributedString(string: "😀").attributedSubstring(from: NSMakeRange(0, 1))
check(recordedArchiveText(half) == [0xD83D])
let binary = try NSKeyedArchiver.archivedData(withRootObject: half, requiringSecureCoding: true)
let restored = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: binary)
check(restored.flatMap(recordedArchiveText) == [0xD83D])

func readArray(_ type: NSArray.Type, from archive: Data) throws -> NSArray? {
    try NSKeyedUnarchiver.unarchivedObject(ofClass: type, from: archive)
}

let arrayArchive = try NSKeyedArchiver.archivedData(withRootObject: NSArray(array: ["entry"]), requiringSecureCoding: true)
let immutableArray = try readArray(NSMutableArray.self, from: arrayArchive)
check(immutableArray?.count == 1 && !(immutableArray is NSMutableArray))

let swiftText = AttributedString("a😀b")
check(Range(NSRange(location: -1, length: 1), in: swiftText) == nil)
check(Range(NSRange(location: 0, length: -1), in: swiftText) == nil)
check(Range(NSRange(location: 1, length: Int.max - 1), in: swiftText) == nil)

struct NumberAttribute: ObjectiveCConvertibleAttributedStringKey {
    typealias Value = Int
    typealias ObjectiveCValue = NSString

    static let name = "NashiTestNumber"

    enum ConversionError: Error { case invalidNumber }

    static func objectiveCValue(for value: Int) throws -> NSString {
        String(value) as NSString
    }

    static func value(for object: NSString) throws -> Int {
        guard let value = Int(object as String) else { throw ConversionError.invalidNumber }
        return value
    }
}

struct NumberScope: AttributeScope {
    let number: NumberAttribute
}

let numberKey = NSAttributedString.Key(NumberAttribute.name)
let number = try AttributeContainer([numberKey: "23" as NSString], including: NumberScope.self)
let convertedNumber: Int? = number[NumberAttribute.self]
check(convertedNumber == 23)
let numberDictionary = try Dictionary(number, including: NumberScope.self)
check(numberDictionary[numberKey].map { type(of: $0) is NSString.Type } == true
    && (numberDictionary[numberKey] as? NSString).map { $0 as String } == "23")
check((try? AttributeContainer([numberKey: "invalid" as NSString], including: NumberScope.self)) == nil)
let codedText = AttributedString("é", attributes: AttributeContainer.languageIdentifier("fr"))
let decodedText = try JSONDecoder().decode(AttributedString.self, from: JSONEncoder().encode(codedText))
check(decodedText == codedText)
print("checks: \(checks)")
