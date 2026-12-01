// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m10_class_of_objects_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let lit: NSString = "x"
    let made = ns(String(repeating: "abcdefgh", count: 8))
    let bridged = (String(repeating: "wxyz", count: 12) + "x") as NSString
    let source = NSMutableString(string: "\u{E9}t\u{E9}")
    let copied = source.copy() as! NSString
    let mutable: NSString = NSMutableString(string: "")
    let all: [NSString] = [lit, made, bridged, copied, mutable]
    r.record("is_mutable", all.map { $0 is NSMutableString })
    r.record("as_mutable", all.map { ($0 as? NSMutableString) != nil })
    r.record("is_nsstring", all.map { ($0 as AnyObject) is NSString })
}
