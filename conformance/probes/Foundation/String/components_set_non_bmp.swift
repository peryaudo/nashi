// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_non_bmp(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let set = CharacterSet(charactersIn: "\u{1F600}")
    r.record("parts", "a\u{1F600}b\u{1F601}c".components(separatedBy: set).map { sc($0) })
}
