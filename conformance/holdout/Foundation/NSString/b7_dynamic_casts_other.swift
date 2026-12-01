// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b7_dynamic_casts_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let s = "\u{E9}t\u{E9}"
    let n = ns("\u{1F600}")
    let m = NSMutableString(string: "m2")
    let sub = "xyz".prefix(1)
    func objUnits(_ x: NSString?) -> [Any] { guard let x else { return [false] }; return [true, units(x)] }
    func strUnits(_ x: String?) -> [Any] { guard let x else { return [false] }; return [true, u16(x)] }
    r.record("string_any_to_nsstring", objUnits((s as Any) as? NSString))
    r.record("string_anyobject_to_nsstring", objUnits((s as AnyObject) as? NSString))
    r.record("string_anyobject_is_nsstring", (s as AnyObject) is NSString)
    r.record("nsstring_any_to_string", strUnits((n as Any) as? String))
    r.record("nsstring_anyobject_to_string", strUnits((n as AnyObject) as? String))
    r.record("mutable_any_to_string", strUnits((m as Any) as? String))
    r.record("nsstring_any_is_string", (n as Any) is String)
    r.record("substring_any_to_nsstring", objUnits((sub as Any) as? NSString))
    r.record("substring_anyobject_to_nsstring", objUnits((sub as AnyObject) as? NSString))
}
