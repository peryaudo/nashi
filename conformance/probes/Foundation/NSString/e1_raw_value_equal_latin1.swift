// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_raw_value_equal_latin1(_ r: Recorder) {
    let e: String.Encoding = .isoLatin1
    r.record("equal", e.rawValue == NSISOLatin1StringEncoding)
}
