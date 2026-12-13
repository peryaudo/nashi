// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_emoji_modifier_literal(_ r: Recorder) {
    let text = "\u{1F44B}\u{1F3FD}"
    func rg(_ o: String.CompareOptions) -> [Int]? {
        text.range(of: "\u{1F44B}", options: o).map { [$0.lowerBound.utf16Offset(in: text), $0.upperBound.utf16Offset(in: text)] }
    }
    r.record("plain", rg([]))
    r.record("literal", rg(.literal))
    r.record("diacriticInsensitive", rg(.diacriticInsensitive))
    let rep = text.replacingOccurrences(of: "\u{1F44B}", with: "X", options: [])
    r.record("replaced", rep.unicodeScalars.map { Int($0.value) })
    let repLit = text.replacingOccurrences(of: "\u{1F44B}", with: "X", options: .literal)
    r.record("replacedLiteral", repLit.unicodeScalars.map { Int($0.value) })
    r.record("compareDI", text.compare("\u{1F44B}", options: .diacriticInsensitive).rawValue)
}
