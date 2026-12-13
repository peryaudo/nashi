// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_rangeOfCharacter_subrange_other(_ r: Recorder) {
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
    let text = "x-y-z-w"
    let set = CharacterSet(charactersIn: "-")
    r.record("a", off(text.rangeOfCharacter(from: set, options: .backwards, range: ix(text, 0)..<ix(text, 4)), text))
    r.record("b", off(text.rangeOfCharacter(from: set, range: ix(text, 2)..<ix(text, 7)), text))
    r.record("c", off(text.rangeOfCharacter(from: set, options: .backwards, range: ix(text, 4)..<ix(text, 7)), text))
    r.record("d", off(text.rangeOfCharacter(from: set, range: ix(text, 6)..<ix(text, 7)), text))
}
