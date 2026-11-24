// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_localizedString_matches_current_locale_scientific(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale.current
    f.numberStyle = .scientific
    r.record("same", NumberFormatter.localizedString(from: 98765.4321, number: .scientific) == f.string(from: 98765.4321))
}
