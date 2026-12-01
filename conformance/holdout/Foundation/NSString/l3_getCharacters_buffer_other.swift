// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l3_getCharacters_buffer_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("q\u{1F600}rs")
    var middle = [UInt16](repeating: 0xFFFF, count: 8)
    s.getCharacters(&middle, range: NSRange(location: 1, length: 2))
    r.record("middle", middle.map { Int($0) })
    var whole = [UInt16](repeating: 0xFFFF, count: 8)
    s.getCharacters(&whole, range: NSRange(location: 0, length: 5))
    r.record("whole", whole.map { Int($0) })
    var empty = [UInt16](repeating: 0xFFFF, count: 8)
    s.getCharacters(&empty, range: NSRange(location: 4, length: 0))
    r.record("empty", empty.map { Int($0) })
}
