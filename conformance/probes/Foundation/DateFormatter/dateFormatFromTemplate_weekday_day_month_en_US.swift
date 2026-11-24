// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_weekday_day_month_en_US(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "EdMMM", options: 0, locale: locale))
}
