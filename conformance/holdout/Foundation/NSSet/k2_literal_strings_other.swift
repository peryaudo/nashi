// SPDX-License-Identifier: Apache-2.0
// K2: an NSSet array literal of three strings: its count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k2_literal_strings_other(_ r: Recorder) {
    let s: NSSet = ["x", "y", "z"]
    r.record("count", s.count)
}
