// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_year_month_day_de_DE(_ r: Recorder) {
    let locale = Locale(identifier: "de_DE")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: locale))
}
