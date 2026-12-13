// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumGroupingDigits_locale_default_pl_PL_four(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "pl_PL")
    f.numberStyle = .decimal
    r.record("min", f.minimumGroupingDigits)
    r.record("four", f.string(from: NSNumber(value: 4321)))
    r.record("five", f.string(from: NSNumber(value: 54321)))
}
