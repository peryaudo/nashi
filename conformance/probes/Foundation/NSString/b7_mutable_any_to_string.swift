// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b7_mutable_any_to_string(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let m = NSMutableString(string: "mutable")
    let v: String? = (m as Any) as? String
    r.record("succeeds", v != nil)
    if let v { r.record("utf16", u16(v)) }
}
