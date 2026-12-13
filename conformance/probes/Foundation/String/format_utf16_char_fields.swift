// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_utf16_char_fields(_ r: Recorder) {
    let s = String(format: "%C%C", UInt16(0xD83D), UInt16(0xDE00))
    r.record("pair", s.unicodeScalars.map { Int($0.value) })
}
