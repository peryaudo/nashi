// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_nil_locale(_ r: Recorder) {
    let viaNil = DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: nil)
    let viaCurrent = DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: Locale.current)
    r.record("isNil", viaNil == nil)
    r.record("equalsCurrentLocale", viaNil == viaCurrent)
}
