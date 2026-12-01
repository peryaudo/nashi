// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_raw_value_equal_utf16be(_ r: Recorder) {
    let e: String.Encoding = .utf16BigEndian
    r.record("equal", e.rawValue == NSUTF16BigEndianStringEncoding)
}
