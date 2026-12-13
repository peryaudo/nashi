// SPDX-License-Identifier: Apache-2.0
// NSLocale.Key.init(rawValue:) with an arbitrary and an empty string.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_locale_key_init_rawValue(_ r: Recorder) {
    r.record("arbitrary", NSLocale.Key(rawValue: "nashi.key").rawValue)
    r.record("empty", NSLocale.Key(rawValue: "").rawValue)
}
