// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_rounding_halves_variant(_ r: Recorder) {
    r.record("value", String(format: "%.0f %.0f %.0f %.2f %.1f", locale: nil, 0.5, 1.5, 2.5, 1.005, 0.25))
}
