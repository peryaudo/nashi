// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t9_empty_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("utf16", u16(ns("abcabc").replacingOccurrences(of: "b", with: "X", options: [], range: NSRange(location: 2, length: 0))))
}
