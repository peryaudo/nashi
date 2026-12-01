// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e8_lengthOfBytes_e_acute_utf32(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("lengthOfBytes", ns("\u{E9}").lengthOfBytes(using: NSUTF32StringEncoding))
}
