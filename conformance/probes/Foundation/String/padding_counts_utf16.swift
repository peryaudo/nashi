// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_counts_utf16(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("emojiExtended", "\u{1F600}".padding(toLength: 4, withPad: "-", startingAt: 0))
    r.record("combiningExtended", sc("e\u{301}".padding(toLength: 4, withPad: "-", startingAt: 0)))
}
