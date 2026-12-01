// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c11_operator_two_spellings_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a: NSString = ns("\u{C5}")
    let b: NSString = ns("A\u{30A}")
    r.record("equal", a == b)
}
