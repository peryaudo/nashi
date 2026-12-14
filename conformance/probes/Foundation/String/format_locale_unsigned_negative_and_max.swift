// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_unsigned_negative_and_max(_ r: Recorder) {
    let us = Locale(identifier: "en_US")
    r.record("negativeAndMax", String(format: "%u %lu", locale: us, -1 as Int32, UInt.max))
    r.record("noLocale", String(format: "%u", locale: nil, -1 as Int32))
    r.record("small", String(format: "%u", locale: us, 7 as Int32))
}
