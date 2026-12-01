// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t10_replacing_append_end_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("utf16", u16(ns("hello").replacingCharacters(in: NSRange(location: 5, length: 0), with: "!")))
}
