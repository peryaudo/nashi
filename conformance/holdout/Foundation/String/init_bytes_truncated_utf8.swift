// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_truncated_utf8(_ r: Recorder) {
    let source: [UInt8] = [0x61, 0xF0, 0x9F]
    r.record("value", String(bytes: source, encoding: .utf8))
}
