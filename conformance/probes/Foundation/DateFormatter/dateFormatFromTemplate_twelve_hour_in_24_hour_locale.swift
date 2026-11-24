// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_twelve_hour_in_24_hour_locale(_ r: Recorder) {
    let locale = Locale(identifier: "de_DE")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "hm", options: 0, locale: locale))
}
