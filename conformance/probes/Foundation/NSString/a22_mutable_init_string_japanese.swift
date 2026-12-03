// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_mutable_init_string_japanese(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("is_mutable", ns("\u{65E5}\u{672C}\u{8A9E}") is NSMutableString)
}
