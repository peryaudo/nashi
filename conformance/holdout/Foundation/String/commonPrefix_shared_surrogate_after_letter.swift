// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_shared_surrogate_after_letter(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let value = "a\u{1F680}".commonPrefix(with: "a\u{1F681}")
    r.record("scalars", sc(value))
}
