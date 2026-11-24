// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_localizedString_nonfinite(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale.current
    f.numberStyle = .percent
    let infinity = NSNumber(value: Double.infinity)
    r.record("same", NumberFormatter.localizedString(from: infinity, number: .percent) == f.string(from: infinity))
}
