// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_32_bit_limits(_ r: Recorder) {
    r.record("value", String(format: "%d %d %u", Int32.min, Int32.max, UInt32.max))
}
