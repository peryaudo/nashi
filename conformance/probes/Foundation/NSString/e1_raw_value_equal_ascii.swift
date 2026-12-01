// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_raw_value_equal_ascii(_ r: Recorder) {
    let e: String.Encoding = .ascii
    r.record("equal", e.rawValue == NSASCIIStringEncoding)
}
