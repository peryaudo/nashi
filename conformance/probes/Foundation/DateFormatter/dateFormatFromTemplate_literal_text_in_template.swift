// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_literal_text_in_template(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    r.record("format", DateFormatter.dateFormat(fromTemplate: "d 'of' MMMM", options: 0, locale: locale))
}
