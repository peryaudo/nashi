// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_members_methods(_ r: Recorder) {
    let f = DateFormatter()
    let parse: (String) -> Date? = f.date(from:)
    let format: (Date) -> String = f.string(from:)
    let template: (String) -> Void = f.setLocalizedDateFormatFromTemplate(_:)
    let object: (AutoreleasingUnsafeMutablePointer<AnyObject?>?, String, UnsafeMutablePointer<NSRange>?) throws -> Void = f.getObjectValue(_:for:range:)
    let localized: (Date, DateFormatter.Style, DateFormatter.Style) -> String = DateFormatter.localizedString(from:dateStyle:timeStyle:)
    let pattern: (String, Int, Locale?) -> String? = DateFormatter.dateFormat(fromTemplate:options:locale:)
    _ = (parse, format, template, object, localized, pattern)
    r.record("compiled", true)
}
