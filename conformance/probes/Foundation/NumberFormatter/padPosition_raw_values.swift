// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_padPosition_raw_values(_ r: Recorder) {
    let positions: [NumberFormatter.PadPosition] = [.beforePrefix, .afterPrefix, .beforeSuffix, .afterSuffix]
    r.record("rawValues", positions.map { $0.rawValue })
}
