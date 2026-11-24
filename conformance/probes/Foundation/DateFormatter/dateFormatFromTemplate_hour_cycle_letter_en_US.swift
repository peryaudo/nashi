// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_hour_cycle_letter_en_US(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "jm", options: 0, locale: locale))
}
