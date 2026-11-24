// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_invalid_utf8(_ r: Recorder) {
    r.record("loneHighByte", String(data: Data([0x61, 0xFF]), encoding: .utf8))
    r.record("strayContinuation", String(data: Data([0x80]), encoding: .utf8))
}
