// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_raw_value_equal_utf16le(_ r: Recorder) {
    let e: String.Encoding = .utf16LittleEndian
    r.record("equal", e.rawValue == NSUTF16LittleEndianStringEncoding)
}
