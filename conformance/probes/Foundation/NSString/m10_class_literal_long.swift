// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m10_class_literal_long(_ r: Recorder) {
    let x: NSString = "0123456789012345678901234567890123456789"
    r.record("length", x.length)
    r.record("is_mutable", x is NSMutableString)
    r.record("as_mutable", (x as? NSMutableString) != nil)
    r.record("is_nsstring", (x as AnyObject) is NSString)
}
