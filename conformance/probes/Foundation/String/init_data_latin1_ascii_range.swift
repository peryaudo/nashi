// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_latin1_ascii_range(_ r: Recorder) {
    r.record("value", String(data: Data([0x48, 0x69, 0x21]), encoding: .isoLatin1))
}
