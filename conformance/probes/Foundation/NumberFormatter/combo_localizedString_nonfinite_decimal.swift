// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_localizedString_nonfinite_decimal(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale.current
    f.numberStyle = .decimal
    let nan = NSNumber(value: Double.nan)
    let neg = NSNumber(value: -Double.infinity)
    r.record("nan", NumberFormatter.localizedString(from: nan, number: .decimal) == f.string(from: nan))
    r.record("neg", NumberFormatter.localizedString(from: neg, number: .decimal) == f.string(from: neg))
}
