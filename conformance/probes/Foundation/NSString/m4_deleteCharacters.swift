// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m4_deleteCharacters(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abcdef")
    m.deleteCharacters(in: NSRange(location: 2, length: 2))
    r.record("middle", units(m))
    m.deleteCharacters(in: NSRange(location: 1, length: 0))
    r.record("empty_middle", units(m))
    m.deleteCharacters(in: NSRange(location: m.length, length: 0))
    r.record("empty_at_length", units(m))
    m.deleteCharacters(in: NSRange(location: 0, length: m.length))
    r.record("whole", units(m))
    let p = NSMutableString(string: "a\u{1F600}b")
    p.deleteCharacters(in: NSRange(location: 1, length: 1))
    r.record("half_pair", units(p))
}
