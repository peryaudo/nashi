// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_year_month_day_ja_JP(_ r: Recorder) {
    let locale = Locale(identifier: "ja_JP")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: locale))
}
