// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m10_class_init_string_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x: NSString = ns(String(repeating: "abcdefghij", count: 4))
    r.record("is_mutable", x is NSMutableString)
    r.record("as_mutable", (x as? NSMutableString) != nil)
    r.record("is_nsstring", (x as AnyObject) is NSString)
}
