// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_init_timeIntervalSinceReferenceDate(_ r: Recorder) {
    let make: (TimeInterval) -> Date = Date.init(timeIntervalSinceReferenceDate:)
    _ = make
    r.record("compiled", true)
}
