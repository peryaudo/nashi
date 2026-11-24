// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_diacritic_insensitive(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("r\u{E9}sum\u{E9} resume".replacingOccurrences(of: "e", with: "_", options: .diacriticInsensitive)))
}
