// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_unsigned(_ r: Recorder) {
    let locale = Locale(identifier: "fr_CH")
    r.record("narrow", String(format: "%u|%u", locale: locale, 12345 as UInt32, 4000000000 as UInt32))
    r.record("long", String(format: "%lu|%llu", locale: locale, 1234567 as UInt, 9876543210 as UInt64))
}
