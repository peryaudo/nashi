// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_long_integers(_ r: Recorder) {
    r.record("value", String(format: "%ld %lld %lu", Int.max, Int64.min, UInt.max))
}
