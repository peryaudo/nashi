// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_exponent_precision_nil_locale(_ r: Recorder) {
    r.record("value", String(format: "%.2e|%.4e|%g|%.2e", locale: nil, 6.02e23, -0.00000456, 3e22, 0.0))
}
