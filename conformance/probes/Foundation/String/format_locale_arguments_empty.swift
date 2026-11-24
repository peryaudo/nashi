// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_arguments_empty(_ r: Recorder) {
    r.record("value", String(format: "static", locale: Locale(identifier: "de_DE"), arguments: []))
}
