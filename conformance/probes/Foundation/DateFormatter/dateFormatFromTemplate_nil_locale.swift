// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateFormatFromTemplate_nil_locale(_ r: Recorder) {
    let viaNil = DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: nil)
    let viaRoot = DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: Locale(identifier: ""))
    let viaPosix = DateFormatter.dateFormat(fromTemplate: "yMMMMd", options: 0, locale: Locale(identifier: "en_US_POSIX"))
    r.record("isNil", viaNil == nil)
    r.record("pattern", viaNil)
    r.record("equalsRootLocale", viaNil == viaRoot)
    r.record("equalsPosixLocale", viaNil == viaPosix)
}
