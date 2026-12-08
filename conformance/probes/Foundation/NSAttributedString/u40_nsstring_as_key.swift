// SPDX-License-Identifier: Apache-2.0
// U40: an NSString "k" cast with as? NSAttributedString.Key: the raw value of the result, or nil.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u40_nsstring_as_key(_ r: Recorder) {
    let a: Any = NSString(string: "k")
    r.record("raw", (a as? NSAttributedString.Key)?.rawValue)
}
