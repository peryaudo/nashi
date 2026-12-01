// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b7_substring_anyobject_to_nsstring(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let sub = "a substring".dropFirst(2)
    let v: NSString? = (sub as AnyObject) as? NSString
    r.record("succeeds", v != nil)
    if let v { r.record("units", units(v)) }
}
