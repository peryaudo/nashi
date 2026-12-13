// SPDX-License-Identifier: Apache-2.0
// Whether a custom NSLocale.Key and its raw String are one AnyHashable entry (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_locale_key_custom_anyhashable(_ r: Recorder) {
    let typed: AnyHashable = NSLocale.Key(rawValue: "nashi.custom")
    let string: AnyHashable = "nashi.custom"
    var byTyped: [AnyHashable: String] = [:]
    byTyped[typed] = "typed"
    var byString: [AnyHashable: String] = [:]
    byString[string] = "string"
    r.record("same_key", typed == string)
    r.record("string_finds_typed", byTyped[string] != nil)
    r.record("typed_finds_string", byString[typed] != nil)
    r.record("set_count", Set([typed, string]).count)
}
