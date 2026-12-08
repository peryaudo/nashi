// SPDX-License-Identifier: Apache-2.0
// T2: description of a set whose one member is a longer string holding a NUL unit beside a non-ASCII unit, as code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t2_control_nul_beside_nonascii(_ r: Recorder) {
    let chars: [unichar] = [0xE9, 0, 0x78]
    let member = NSString(characters: chars, length: chars.count)
    let d = NSSet(array: [member]).description
    r.record("member", units(member as String))
    r.record("units", units(d))
}
