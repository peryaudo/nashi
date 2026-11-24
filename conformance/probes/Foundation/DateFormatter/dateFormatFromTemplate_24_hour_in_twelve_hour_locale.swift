// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_24_hour_in_twelve_hour_locale(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "Hm", options: 0, locale: locale))
}
