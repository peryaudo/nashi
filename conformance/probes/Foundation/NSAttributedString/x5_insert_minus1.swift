// SPDX-License-Identifier: Apache-2.0
// X5: insert("X", at: -1) on "abcdef": the string (may end the process).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_x5_insert_minus1(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcdef")
    m.insert(NSAttributedString(string: "X"), at: -1)
    r.record("string", m.string)
}
