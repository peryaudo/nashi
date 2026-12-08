// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.timeIntervalSinceNow: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_timeIntervalSinceNow(_ r: Recorder) {
    let f: (NSDate) -> TimeInterval = { $0.timeIntervalSinceNow }
    _ = f
    r.record("compiled", true)
}
