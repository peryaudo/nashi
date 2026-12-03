// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a20_maximumLength_xyz_utf16_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("length", ns("xyz").maximumLengthOfBytes(using: NSUTF16StringEncoding))
}
