// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m4_deleteCharacters_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "0123456789")
    m.deleteCharacters(in: NSRange(location: 5, length: 3))
    r.record("middle", units(m))
    m.deleteCharacters(in: NSRange(location: 0, length: 0))
    r.record("empty_middle", units(m))
    m.deleteCharacters(in: NSRange(location: m.length, length: 0))
    r.record("empty_at_length", units(m))
    m.deleteCharacters(in: NSRange(location: 0, length: m.length))
    r.record("whole", units(m))
    let p = NSMutableString(string: "\u{1F44D}")
    p.deleteCharacters(in: NSRange(location: 0, length: 1))
    r.record("half_pair", units(p))
}
