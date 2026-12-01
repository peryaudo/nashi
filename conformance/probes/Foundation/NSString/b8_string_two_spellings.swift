// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b8_string_two_spellings(_ r: Recorder) {
    let a: String = "\u{E9}"
    let b: String = "e\u{301}"
    r.record("equal", a == b)
}
