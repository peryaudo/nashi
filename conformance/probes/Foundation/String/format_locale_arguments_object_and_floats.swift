// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_arguments_object_and_floats(_ r: Recorder) {
    r.record("value", String(format: "%.3f %@ %.1f", locale: Locale(identifier: "de_DE"), arguments: [-2.25, "cm", 1234567.5]))
}
