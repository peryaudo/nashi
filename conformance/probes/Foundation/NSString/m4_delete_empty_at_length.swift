// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m4_delete_empty_at_length(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abcdef")
    m.deleteCharacters(in: NSRange(location: 6, length: 0))
    r.record("units", units(m))
}
