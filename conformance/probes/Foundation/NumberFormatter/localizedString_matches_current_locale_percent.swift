// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_localizedString_matches_current_locale_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale.current
    f.numberStyle = .percent
    r.record("same", NumberFormatter.localizedString(from: 0.25, number: .percent) == f.string(from: 0.25))
}
