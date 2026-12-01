// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m10_class_copy_of_mutable_long(_ r: Recorder) {
    let source = NSMutableString(string: String(repeating: "0123456789", count: 4))
    let x: NSString = source.copy() as! NSString
    r.record("is_mutable", x is NSMutableString)
    r.record("as_mutable", (x as? NSMutableString) != nil)
    r.record("is_nsstring", (x as AnyObject) is NSString)
}
