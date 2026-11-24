// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_weekday_day_month_fr_FR(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "EdMMM", options: 0, locale: locale))
}
