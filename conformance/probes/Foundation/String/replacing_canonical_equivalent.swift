// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_canonical_equivalent(_ r: Recorder) {
    func sc(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    r.record("value", sc("a\u{E9}b".replacingOccurrences(of: "e\u{301}", with: "-")))
}
