// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_truncate_surrogate_tail(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let value = "\u{1F680}z".padding(toLength: 1, withPad: "+", startingAt: 0)
    r.record("scalars", sc(value))
    r.record("utf16Count", value.utf16.count)
}
