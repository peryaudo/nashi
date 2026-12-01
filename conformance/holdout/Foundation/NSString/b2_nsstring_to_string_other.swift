// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b2_nsstring_to_string_other(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let codes: [[UInt16]] = [Array("Zz".utf16), [0xF1], [0x6E, 0x303], [0xD83D, 0xDC4D], [0]]
    let objects = codes.map { NSString(characters: $0, length: $0.count) }
    r.record("as_equals_init", objects.map { ($0 as String) == String($0) })
    r.record("utf16", objects.map { u16($0 as String) })
    r.record("init_utf16", objects.map { u16(String($0)) })
}
