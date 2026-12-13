// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_template_other(_ r: Recorder) {
    func sc(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    func sco(_ s: String?) -> [String]? { guard let s else { return nil }; return sc(s) }
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    func ix(_ s: String, _ n: Int) -> String.Index { String.Index(utf16Offset: n, in: s) }
    func bytes(_ d: Data?) -> [Int]? { guard let d else { return nil }; return d.map { Int($0) } }
    func run(_ text: String, _ options: String.EnumerationOptions) -> ([String], [[Int]], [[Int]]) {
        var a: [String] = []; var b: [[Int]] = []; var c: [[Int]] = []
        text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: options) { s, rg, outer, _ in
            a.append(s ?? "<nil>"); b.append(off(rg, text) ?? []); c.append(off(outer, text) ?? [])
        }
        return (a, b, c)
    }
    r.record("a", "2026-12-13".replacingOccurrences(of: "(\\d+)-(\\d+)-(\\d+)", with: "$3/$2/$1", options: .regularExpression))
    r.record("b", "ab".replacingOccurrences(of: "(a)(b)", with: "$2$2$1$0", options: .regularExpression))
    r.record("c", "a.b".replacingOccurrences(of: "\\.", with: "\\\\", options: .regularExpression))
    r.record("d", "xy".replacingOccurrences(of: "(x)", with: "\\$1", options: .regularExpression))
}
