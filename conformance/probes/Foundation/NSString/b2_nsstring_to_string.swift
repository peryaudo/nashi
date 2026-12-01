// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b2_nsstring_to_string(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let codes: [[UInt16]] = [Array("abc".utf16), [0xE9], [0x65, 0x301], [0xD83D, 0xDE00], [0x61, 0, 0x62], []]
    let objects = codes.map { NSString(characters: $0, length: $0.count) }
    r.record("as_equals_init", objects.map { ($0 as String) == String($0) })
    r.record("utf16", objects.map { u16($0 as String) })
    r.record("init_utf16", objects.map { u16(String($0)) })
}
