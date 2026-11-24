// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_precision_other(_ r: Recorder) {
    r.record("value", String(format: "[%8.3f][%.1f][%-7.0f]", locale: nil, 2.71828, 99.95, 42.4))
}
