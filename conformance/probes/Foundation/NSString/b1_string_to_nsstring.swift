// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b1_string_to_nsstring(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let texts: [String] = ["abc", "\u{E9}", "e\u{301}", "\u{1F600}", "a\u{0}b", ""]
    r.record("units_equal_utf16", texts.map { units($0 as NSString) == u16($0) })
    r.record("units", texts.map { units($0 as NSString) })
}
