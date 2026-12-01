// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b7_nsstring_anyobject_to_string_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let n = ns("pqr")
    let v: String? = (n as AnyObject) as? String
    r.record("succeeds", v != nil)
    if let v { r.record("utf16", u16(v)) }
}
