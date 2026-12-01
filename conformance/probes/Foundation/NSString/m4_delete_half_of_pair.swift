// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m4_delete_half_of_pair(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "a\u{1F600}b")
    m.deleteCharacters(in: NSRange(location: 1, length: 1))
    r.record("units", units(m))
}
