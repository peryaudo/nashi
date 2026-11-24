// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_localizedString_nan(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale.current
    f.numberStyle = .decimal
    let nan = NSNumber(value: Double.nan)
    r.record("same", NumberFormatter.localizedString(from: nan, number: .decimal) == f.string(from: nan))
    r.record("isEmpty", NumberFormatter.localizedString(from: nan, number: .decimal).isEmpty)
}
