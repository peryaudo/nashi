// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e8_lengthOfBytes_face_utf32(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("lengthOfBytes", ns("\u{1F600}").lengthOfBytes(using: NSUTF32StringEncoding))
}
