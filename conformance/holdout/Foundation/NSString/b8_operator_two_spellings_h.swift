// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b8_operator_two_spellings_h(_ r: Recorder) {
    let a: String = "\u{FC}"
    let b: String = "u\u{308}"
    r.record("equal", (a as NSString) == (b as NSString))
}
