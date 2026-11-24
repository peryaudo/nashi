// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_special_values(_ r: Recorder) {
    r.record("value", String(format: "%f %f %f %f %.1f", locale: nil, Double.nan, Double.infinity, -Double.infinity, -0.0, -0.04))
    r.record("upper", String(format: "%F %E %G", locale: nil, Double.nan, Double.infinity, -Double.infinity))
}
