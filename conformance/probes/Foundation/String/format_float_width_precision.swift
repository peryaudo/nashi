// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_width_precision(_ r: Recorder) {
    r.record("value", String(format: "[%.0f][%.3f][%10.2f][%-10.2f][%010.2f][%+.1f]", locale: nil, 2.5, 2.0, 3.14159, 3.14159, -3.14159, 1.25))
}
