// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_latin1_lossy_latin_combining(_ r: Recorder) {
    func bytes(_ s: String) -> [Int]? {
        guard let d = s.data(using: .isoLatin1, allowLossyConversion: true) else { return nil }
        return d.map { Int($0) }
    }
    r.record("qAcute", bytes("q\u{301}"))
    r.record("eAcuteComposable", bytes("e\u{301}"))
    r.record("eDotBelowAcute", bytes("e\u{323}\u{301}"))
    r.record("zCaron", bytes("z\u{30C}"))
}
