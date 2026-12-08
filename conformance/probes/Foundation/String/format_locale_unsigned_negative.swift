// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_unsigned_negative(_ r: Recorder) {
    let us = Locale(identifier: "en_US")
    r.record("us", String(format: "[%hhu][%hu][%u]", locale: us,
        Int32(-1), Int32(-1), Int32(-1)))
    r.record("nil", String(format: "[%hhu][%hu][%u]", locale: nil, Int32(-1), Int32(-1), Int32(-1)))
    r.record("negativeAndMax", String(format: "%u %lu", locale: us, -1 as Int32, UInt.max))
    r.record("noLocale", String(format: "%u", locale: nil, -1 as Int32))
    r.record("small", String(format: "%u", locale: us, 7 as Int32))
}
