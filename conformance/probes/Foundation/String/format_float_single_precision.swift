// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_single_precision(_ r: Recorder) {
    let single: Float = 0.1
    r.record("value", String(format: "%.10f", locale: nil, single))
}
