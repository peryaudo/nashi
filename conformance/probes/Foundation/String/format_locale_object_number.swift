// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_object_number(_ r: Recorder) {
    r.record("german", String(format: "%@", locale: Locale(identifier: "de_DE"), NSNumber(value: 1234.5)))
    r.record("noLocale", String(format: "%@", locale: nil, NSNumber(value: 1234.5)))
}
