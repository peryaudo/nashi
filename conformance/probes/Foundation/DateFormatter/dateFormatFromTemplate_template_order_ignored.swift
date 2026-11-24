// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_template_order_ignored(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let first = DateFormatter.dateFormat(fromTemplate: "dMy", options: 0, locale: locale)
    let second = DateFormatter.dateFormat(fromTemplate: "yMd", options: 0, locale: locale)
    r.record("first", first)
    r.record("equal", first == second)
}
