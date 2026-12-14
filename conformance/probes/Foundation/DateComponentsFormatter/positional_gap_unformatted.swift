// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_gap_unformatted(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.unitsStyle = .positional
    f.allowedUnits = [.hour, .second]
    r.record("units", f.allowedUnits.rawValue)
    r.record("style", f.unitsStyle.rawValue)
}
