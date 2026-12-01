// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c11_operator_case(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a: NSString = ns("abc")
    let b: NSString = ns("ABC")
    r.record("equal", a == b)
}
