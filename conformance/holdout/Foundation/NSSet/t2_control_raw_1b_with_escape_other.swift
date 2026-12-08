// SPDX-License-Identifier: Apache-2.0
// T2: description of a set whose one member is a longer string holding a control character, as code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t2_control_raw_1b_with_escape_other(_ r: Recorder) {
    let chars: [unichar] = [0x1B, 0x78, 0x0D]
    let member = NSString(characters: chars, length: chars.count)
    let d = NSSet(array: [member]).description
    r.record("member", units(member as String))
    r.record("units", units(d))
}
