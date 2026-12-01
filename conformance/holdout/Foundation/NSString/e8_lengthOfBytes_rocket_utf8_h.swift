// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e8_lengthOfBytes_rocket_utf8_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("lengthOfBytes", ns("\u{1F680}").lengthOfBytes(using: NSUTF8StringEncoding))
}
