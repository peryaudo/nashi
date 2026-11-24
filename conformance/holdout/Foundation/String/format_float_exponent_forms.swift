// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_exponent_forms(_ r: Recorder) {
    r.record("value", String(format: "%e|%.2e|%g", locale: nil, 0.000123, 98765.4321, 1e21))
}
