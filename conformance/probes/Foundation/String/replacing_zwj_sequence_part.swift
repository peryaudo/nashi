// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_zwj_sequence_part(_ r: Recorder) {
    func sc(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    r.record("value", sc("\u{1F468}\u{200D}\u{1F469}".replacingOccurrences(of: "\u{1F468}", with: "-")))
}
