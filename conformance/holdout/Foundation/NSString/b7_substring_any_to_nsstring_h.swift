// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b7_substring_any_to_nsstring_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let sub = "another one".dropFirst(4)
    let v: NSString? = (sub as Any) as? NSString
    r.record("succeeds", v != nil)
    if let v { r.record("units", units(v)) }
}
