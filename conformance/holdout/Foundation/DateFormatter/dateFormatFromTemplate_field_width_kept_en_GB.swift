// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_field_width_kept_en_GB(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "yyMMMMEEEEd", options: 0, locale: locale))
}
