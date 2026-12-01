// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k4_constant_as_uint(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let e: UInt = NSUTF8StringEncoding
    r.record("lengthOfBytes", ns("abc").lengthOfBytes(using: e))
}
