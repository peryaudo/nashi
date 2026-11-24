// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_arguments_float(_ r: Recorder) {
    r.record("noLocale", String(format: "%.1f", locale: nil, arguments: [7.25]))
    r.record("french", String(format: "%.1f", locale: Locale(identifier: "fr_FR"), arguments: [7.25]))
}
