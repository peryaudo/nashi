// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_truncated_four_byte_utf8(_ r: Recorder) {
    let source: [UInt8] = [0x41, 0x42, 0xF4, 0x8F, 0xBF]
    r.record("value", String(bytes: source, encoding: .utf8))
}
