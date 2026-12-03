// SPDX-License-Identifier: Apache-2.0
// E1: rawValue of each case of QualityOfService.
import Foundation
import ProbeKit

func probe_Foundation_Threading_e1_qos_raw_values(_ r: Recorder) {
    r.record("userInteractive", QualityOfService.userInteractive.rawValue)
    r.record("userInitiated", QualityOfService.userInitiated.rawValue)
    r.record("utility", QualityOfService.utility.rawValue)
    r.record("background", QualityOfService.background.rawValue)
    r.record("default", QualityOfService.default.rawValue)
}
