// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_localizedString_matches_unconfigured_locale(_ r: Recorder) {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    r.record("same", NumberFormatter.localizedString(from: 7654.321, number: .decimal) == f.string(from: 7654.321))
}
