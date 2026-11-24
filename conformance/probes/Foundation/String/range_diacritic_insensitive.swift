// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_diacritic_insensitive(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "na\u{EF}ve"
    r.record("standard", off(text.range(of: "naive"), text))
    r.record("insensitive", off(text.range(of: "naive", options: .diacriticInsensitive), text))
}
