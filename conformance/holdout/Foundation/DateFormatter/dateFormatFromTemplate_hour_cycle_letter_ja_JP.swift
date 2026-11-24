// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_hour_cycle_letter_ja_JP(_ r: Recorder) {
    let locale = Locale(identifier: "ja_JP")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "jms", options: 0, locale: locale))
}
