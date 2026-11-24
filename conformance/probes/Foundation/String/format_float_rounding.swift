// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_rounding(_ r: Recorder) {
    r.record("halves", String(format: "%.0f %.0f %.0f %.0f", locale: nil, 0.5, 1.5, 2.5, 3.5))
    r.record("hundredths", String(format: "%.2f %.2f %.1f", locale: nil, 1.005, 2.675, 0.25))
}
