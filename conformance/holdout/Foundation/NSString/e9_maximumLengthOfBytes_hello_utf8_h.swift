// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e9_maximumLengthOfBytes_hello_utf8_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("hello")
    let m = s.maximumLengthOfBytes(using: NSUTF8StringEncoding)
    r.record("maximumLengthOfBytes", m)
    r.record("at_least_exact", m >= s.lengthOfBytes(using: NSUTF8StringEncoding))
}
