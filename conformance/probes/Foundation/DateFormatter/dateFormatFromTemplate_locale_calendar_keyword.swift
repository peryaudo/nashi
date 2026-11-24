// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_locale_calendar_keyword(_ r: Recorder) {
    let locale = Locale(identifier: "en_US@calendar=japanese")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: locale))
}
