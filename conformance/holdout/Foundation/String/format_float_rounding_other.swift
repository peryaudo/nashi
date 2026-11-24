// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_rounding_other(_ r: Recorder) {
    r.record("value", String(format: "%.0f %.0f %.1f", locale: nil, 4.5, 5.5, 0.35))
}
