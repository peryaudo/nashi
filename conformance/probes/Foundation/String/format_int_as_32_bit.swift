// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_int_as_32_bit(_ r: Recorder) {
    let wide = 0x1_0000_0002
    r.record("value", String(format: "%d", wide))
}
