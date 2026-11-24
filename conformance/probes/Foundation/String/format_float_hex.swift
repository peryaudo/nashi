// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_hex(_ r: Recorder) {
    r.record("value", String(format: "%a %A", locale: nil, 1.0, 0.5))
}
