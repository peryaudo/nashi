// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_canonical_mixed_forms_variant(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("decomposedReceiver", sc("a\u{30A}b".replacingOccurrences(of: "\u{E5}", with: "X")))
    r.record("decomposedReceiverLiteral", sc("a\u{30A}b".replacingOccurrences(of: "\u{E5}", with: "X", options: .literal)))
    r.record("precomposedReceiver", sc("\u{E5}b".replacingOccurrences(of: "a\u{30A}", with: "Y")))
    r.record("caseInsensitive", sc("Ab aB AB".replacingOccurrences(of: "aB", with: "-", options: .caseInsensitive)))
}
