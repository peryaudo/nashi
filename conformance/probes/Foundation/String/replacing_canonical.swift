// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_canonical(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("standard", sc("caf\u{E9}".replacingOccurrences(of: "e\u{301}", with: "E")))
    r.record("literal", sc("caf\u{E9}".replacingOccurrences(of: "e\u{301}", with: "E", options: .literal)))
}
