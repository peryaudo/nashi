// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_localizedString_matches_current_locale_none(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale.current
    f.numberStyle = .none
    r.record("same", NumberFormatter.localizedString(from: 1234.5678, number: .none) == f.string(from: 1234.5678))
}
