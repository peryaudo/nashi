// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b7_nsstring_any_is_string(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let n = ns("world")
    r.record("is", (n as Any) is String)
}
