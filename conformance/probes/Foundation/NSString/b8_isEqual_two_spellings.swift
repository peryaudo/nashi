// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b8_isEqual_two_spellings(_ r: Recorder) {
    let a: String = "\u{E9}"
    let b: String = "e\u{301}"
    let any: Any? = b
    r.record("isEqual", (a as NSString).isEqual(any))
}
