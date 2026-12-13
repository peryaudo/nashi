// SPDX-License-Identifier: Apache-2.0
// Holdout: union and intersection of options.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_option_union(_ r: Recorder) {
    typealias O = ProcessInfo.ActivityOptions
    let u = O.idleDisplaySleepDisabled.union(.background)
    r.record("raw", String(u.rawValue))
    r.record("has_background", u.contains(.background))
}
