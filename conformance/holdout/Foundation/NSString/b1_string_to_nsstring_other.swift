// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b1_string_to_nsstring_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let texts: [String] = ["Zz", "\u{F1}", "n\u{303}", "\u{1F44D}\u{1F3FD}", "\u{0}"]
    r.record("units_equal_utf16", texts.map { units($0 as NSString) == u16($0) })
    r.record("units", texts.map { units($0 as NSString) })
}
