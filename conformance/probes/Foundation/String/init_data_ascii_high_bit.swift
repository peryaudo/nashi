// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_ascii_high_bit(_ r: Recorder) {
    r.record("value", String(data: Data([0x61, 0xC3]), encoding: .ascii))
}
