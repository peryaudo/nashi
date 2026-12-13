// SPDX-License-Identifier: Apache-2.0
// The raw value of NSLocale.Key.decimalSeparator.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_locale_key_rawValue_decimalSeparator(_ r: Recorder) {
    r.record("raw", NSLocale.Key.decimalSeparator.rawValue)
}
