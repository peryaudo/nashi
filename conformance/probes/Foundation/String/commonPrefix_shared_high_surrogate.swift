// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_shared_high_surrogate(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let value = "\u{1F600}".commonPrefix(with: "\u{1F601}")
    r.record("scalars", sc(value))
    r.record("utf16Count", value.utf16.count)
}
