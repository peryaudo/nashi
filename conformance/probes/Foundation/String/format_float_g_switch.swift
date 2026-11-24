// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_g_switch(_ r: Recorder) {
    r.record("value", String(format: "%g %g %g %g %g", locale: nil, 0.0001, 0.00001, 123456.0, 1234567.0, 100.0))
}
