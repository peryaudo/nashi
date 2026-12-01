// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c11_operator_two_spellings(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a: NSString = ns("\u{E9}")
    let b: NSString = ns("e\u{301}")
    r.record("equal", a == b)
}
