// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_invalid(_ r: Recorder) {
    let source: [UInt8] = [0x68, 0xFF]
    r.record("value", String(bytes: source, encoding: .utf8))
}
