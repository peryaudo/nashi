// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_canonical_decomposed_receiver(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("standard", sc("u\u{308}ber".replacingOccurrences(of: "\u{FC}", with: "U")))
    r.record("literal", sc("u\u{308}ber".replacingOccurrences(of: "\u{FC}", with: "U", options: .literal)))
}
