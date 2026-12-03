// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a21_smallestEncoding_mutable_reset(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = NSMutableString(string: "\u{E9}")
    x.setString("abc")
    r.record("smallestEncoding", Int(x.smallestEncoding))
}
