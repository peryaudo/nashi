// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_ascii_lossy_latin_combining(_ r: Recorder) {
    func bytes(_ s: String) -> [Int]? {
        guard let d = s.data(using: .ascii, allowLossyConversion: true) else { return nil }
        return d.map { Int($0) }
    }
    r.record("qAcute", bytes("q\u{301}"))
    r.record("eTwoMarks", bytes("e\u{301}\u{323}"))
    r.record("xDiaeresis", bytes("x\u{308}y"))
    r.record("markFirst", bytes("\u{301}a"))
}
