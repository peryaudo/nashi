// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e7_canBeConverted_japanese_utf16(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("\u{65E5}\u{672C}")
    let can = s.canBeConverted(to: NSUTF16StringEncoding)
    r.record("canBeConverted", can)
    r.record("equals_data_not_nil", can == (s.data(using: NSUTF16StringEncoding) != nil))
}
