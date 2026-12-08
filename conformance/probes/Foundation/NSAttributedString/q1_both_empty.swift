// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of two empty attributed strings.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_q1_both_empty(_ r: Recorder) {
    r.record("equal", NSAttributedString(string: "").isEqual(to: NSAttributedString(string: "")))
}
