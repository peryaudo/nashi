// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_truncate_surrogate(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let value = "a\u{1F600}b".padding(toLength: 2, withPad: "-", startingAt: 0)
    r.record("scalars", sc(value))
    r.record("utf16Count", value.utf16.count)
}
