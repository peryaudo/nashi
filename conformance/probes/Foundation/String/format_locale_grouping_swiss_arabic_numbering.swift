// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_arabic_numbering(_ r: Recorder) {
    let locale = Locale(identifier: "fr-CH-u-nu-arab")
    r.record("integer", String(format: "%ld|%ld", locale: locale, 12345, -9876543))
}
