// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_mac_roman(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("accents", bytes("caf\u{E9} \u{FC}\u{F1}".data(using: .macOSRoman)))
    r.record("euro", bytes("\u{20AC}".data(using: .macOSRoman)))
    r.record("kana", bytes("\u{3042}".data(using: .macOSRoman)))
    r.record("empty", bytes("".data(using: .macOSRoman)))
}
