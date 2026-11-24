// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_static_timeIntervalSinceReferenceDate(_ r: Recorder) {
    func read() -> TimeInterval { Date.timeIntervalSinceReferenceDate }
    let reader: () -> TimeInterval = read
    _ = reader
    r.record("compiled", true)
}
