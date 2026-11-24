// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_timeIntervalSince(_ r: Recorder) {
    let interval: (Date) -> (Date) -> TimeInterval = Date.timeIntervalSince(_:)
    _ = interval
    r.record("compiled", true)
}
