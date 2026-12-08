// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of plain "abcd" against plain "abce".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_q1_different_text(_ r: Recorder) {
    r.record("equal", NSAttributedString(string: "abcd").isEqual(to: NSAttributedString(string: "abce")))
}
