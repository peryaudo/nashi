// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_init_timeInterval_since(_ r: Recorder) {
    let make: (TimeInterval, Date) -> Date = Date.init(timeInterval:since:)
    _ = make
    r.record("compiled", true)
}
