// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_mac_roman_precomposed(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("eAcute", bytes("e\u{301}".data(using: .macOSRoman)))
    r.record("aUmlaut", bytes("a\u{308}b".data(using: .macOSRoman)))
    r.record("nTilde", bytes("n\u{303}".data(using: .macOSRoman)))
    r.record("loneMark", bytes("\u{301}".data(using: .macOSRoman)))
    r.record("noPrecomposed", bytes("q\u{301}".data(using: .macOSRoman)))
}
