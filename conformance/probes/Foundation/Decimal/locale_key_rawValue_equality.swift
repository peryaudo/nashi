// SPDX-License-Identifier: Apache-2.0
// NSLocale.Key equality and hashing follow the raw value (U5).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_locale_key_rawValue_equality(_ r: Recorder) {
    let typed = NSLocale.Key.decimalSeparator
    let rebuilt = NSLocale.Key(rawValue: typed.rawValue)
    let other = NSLocale.Key(rawValue: "NSDecimalSeparator")
    r.record("rebuilt_equal", rebuilt == typed)
    r.record("other_equal", other == typed)
    r.record("set_count", Set([typed, rebuilt, other]).count)
}
