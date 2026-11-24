// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_invalid_continuation(_ r: Recorder) {
    r.record("value", String(data: Data([0x61, 0xC3, 0x28]), encoding: .utf8))
}
