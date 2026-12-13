// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_surrogate_and_canonical(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("sharedHighSurrogate", sc("xy\u{1F300}".commonPrefix(with: "xy\u{1F301}")))
    r.record("precomposedFirst", sc("na\u{EF}ve".commonPrefix(with: "nai\u{308}vet\u{E9}")))
    r.record("decomposedFirst", sc("nai\u{308}x".commonPrefix(with: "na\u{EF}y")))
    r.record("insensitiveMixed", "HELlo wORLD".commonPrefix(with: "helLO WorLd!", options: .caseInsensitive))
}
