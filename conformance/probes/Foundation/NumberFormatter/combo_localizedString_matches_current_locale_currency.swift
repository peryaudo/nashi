// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_localizedString_matches_current_locale_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale.current
    f.numberStyle = .currencyAccounting
    r.record("same", NumberFormatter.localizedString(from: -1234.5, number: .currencyAccounting) == f.string(from: -1234.5))
}
