// SPDX-License-Identifier: Apache-2.0
// C5: an attributed string is not an NSString.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_c5_not_nsstring(_ r: Recorder) {
    let s: AnyObject = NSAttributedString(string: "abc")
    r.record("string", s is NSString)
}
