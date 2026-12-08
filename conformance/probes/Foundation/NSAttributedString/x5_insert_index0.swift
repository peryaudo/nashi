// SPDX-License-Identifier: Apache-2.0
// X5: insert("X", at: 0) on "abcdef": the string (the bound short of index -1, which ended the process).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_x5_insert_index0(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcdef")
    m.insert(NSAttributedString(string: "X"), at: 0)
    r.record("string", m.string)
}
