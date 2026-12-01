// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b8_operator_equal_text(_ r: Recorder) {
    let a: String = "abc"
    let b: String = "abc"
    r.record("equal", (a as NSString) == (b as NSString))
}
