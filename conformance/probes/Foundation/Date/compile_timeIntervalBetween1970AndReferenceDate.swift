// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_timeIntervalBetween1970AndReferenceDate(_ r: Recorder) {
    let value: Double = Date.timeIntervalBetween1970AndReferenceDate
    _ = value
    r.record("compiled", true)
}
