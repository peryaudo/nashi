// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_hour_cycle_letter_fr_FR(_ r: Recorder) {
    let locale = Locale(identifier: "fr_FR")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "jm", options: 0, locale: locale))
}
