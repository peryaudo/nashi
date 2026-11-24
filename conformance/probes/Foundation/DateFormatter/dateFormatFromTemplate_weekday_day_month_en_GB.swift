// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_weekday_day_month_en_GB(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "EdMMM", options: 0, locale: locale))
}
