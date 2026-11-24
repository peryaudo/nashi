// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_characters(_ r: Recorder) {
    r.record("value", String(format: "%c%c|%C%C", Int32(72), Int32(105), UInt16(0x3042), UInt16(0xE9)))
}
