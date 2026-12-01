// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m10_class_of_objects(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let lit: NSString = "lit"
    let made = ns(String(repeating: "0123456789", count: 4))
    let bridged = (String(repeating: "abcd", count: 10) + "x") as NSString
    let source = NSMutableString(string: "mutable")
    let copied = source.copy() as! NSString
    let mutable: NSString = NSMutableString(string: "m")
    let all: [NSString] = [lit, made, bridged, copied, mutable]
    r.record("is_mutable", all.map { $0 is NSMutableString })
    r.record("as_mutable", all.map { ($0 as? NSMutableString) != nil })
    r.record("is_nsstring", all.map { ($0 as AnyObject) is NSString })
}
