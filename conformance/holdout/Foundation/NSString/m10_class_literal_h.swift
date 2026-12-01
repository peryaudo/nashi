// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m10_class_literal_h(_ r: Recorder) {
    let x: NSString = "other"
    r.record("is_mutable", x is NSMutableString)
    r.record("as_mutable", (x as? NSMutableString) != nil)
    r.record("is_nsstring", (x as AnyObject) is NSString)
}
