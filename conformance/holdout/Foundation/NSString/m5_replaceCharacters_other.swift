// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m5_replaceCharacters_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abcdefg")
    m.replaceCharacters(in: NSRange(location: 2, length: 2), with: "XY")
    r.record("middle", units(m))
    m.replaceCharacters(in: NSRange(location: 0, length: 0), with: ">")
    r.record("insert_start", units(m))
    m.replaceCharacters(in: NSRange(location: m.length, length: 0), with: "<")
    r.record("append_end", units(m))
    m.replaceCharacters(in: NSRange(location: 5, length: 1), with: "123")
    r.record("longer", units(m))
    m.replaceCharacters(in: NSRange(location: 0, length: 8), with: "z")
    r.record("shorter", units(m))
    m.replaceCharacters(in: NSRange(location: 0, length: m.length), with: "")
    r.record("whole_empty", units(m))
}
