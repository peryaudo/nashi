// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e9_maximumLengthOfBytes_abc_ascii(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("abc")
    let m = s.maximumLengthOfBytes(using: NSASCIIStringEncoding)
    r.record("maximumLengthOfBytes", m)
    r.record("at_least_exact", m >= s.lengthOfBytes(using: NSASCIIStringEncoding))
}
