// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_utf8_malformed(_ r: Recorder) {
    r.record("truncated", String(data: Data([0xE2, 0x82]), encoding: .utf8))
    r.record("overlong", String(data: Data([0xC0, 0x80]), encoding: .utf8))
    r.record("surrogate", String(data: Data([0xED, 0xA0, 0x80]), encoding: .utf8))
    r.record("beyondRange", String(data: Data([0xF4, 0x90, 0x80, 0x80]), encoding: .utf8))
}
