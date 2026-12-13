// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_char_field_bytes(_ r: Recorder) {
    let a = String(format: "[%3c][%-3c][%C]", Int32(0), Int32(0), UInt16(0))
    r.record("zeroes", a.unicodeScalars.map { Int($0.value) })
    let b = String(format: "%c%c", Int32(0xC3), Int32(0xA9))
    r.record("highBytes", b.unicodeScalars.map { Int($0.value) })
}
