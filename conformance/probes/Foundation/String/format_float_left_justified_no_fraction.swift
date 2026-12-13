// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_left_justified_no_fraction(_ r: Recorder) {
    r.record("value", String(format: "[%-6.0f][%-8.0f]", locale: nil, 7.8, -3.2))
}
