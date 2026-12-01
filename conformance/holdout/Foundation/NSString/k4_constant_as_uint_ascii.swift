// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k4_constant_as_uint_ascii(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let e: UInt = NSASCIIStringEncoding
    r.record("lengthOfBytes", ns("abcde").lengthOfBytes(using: e))
}
