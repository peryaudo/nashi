// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_mark_other(_ r: Recorder) {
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
    let text = "ae\u{301}b"
    let scalars = text.unicodeScalars
    let mark = scalars.index(scalars.startIndex, offsetBy: 2)
    r.record("removeMark", sc(text.replacingCharacters(in: mark..<scalars.index(after: mark), with: "")))
    let e = scalars.index(scalars.startIndex, offsetBy: 1)
    r.record("removeBase", sc(text.replacingCharacters(in: e..<scalars.index(after: e), with: "")))
    r.record("addMark", sc(text.replacingCharacters(in: mark..<mark, with: "\u{323}")))
}
