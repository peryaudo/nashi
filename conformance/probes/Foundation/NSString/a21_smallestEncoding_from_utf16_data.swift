// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a21_smallestEncoding_from_utf16_data(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = NSString(data: Data([0xFE, 0xFF, 0x00, 0x61, 0x00, 0x62, 0x00, 0x63]), encoding: NSUTF16StringEncoding)!
    r.record("smallestEncoding", Int(x.smallestEncoding))
}
