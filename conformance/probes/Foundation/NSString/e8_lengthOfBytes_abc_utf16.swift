// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e8_lengthOfBytes_abc_utf16(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("lengthOfBytes", ns("abc").lengthOfBytes(using: NSUTF16StringEncoding))
}
