// SPDX-License-Identifier: Apache-2.0
// Reentrant reads during run coalescing and reverse enumeration (E4, M9).
import Foundation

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
print("checks: \(checks)")
