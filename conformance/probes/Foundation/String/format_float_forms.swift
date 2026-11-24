// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_forms(_ r: Recorder) {
    r.record("value", String(format: "%f|%e|%E|%g|%G", locale: nil, 1234.5678, 1234.5678, 1234.5678, 1234.5678, 0.00001234))
}
