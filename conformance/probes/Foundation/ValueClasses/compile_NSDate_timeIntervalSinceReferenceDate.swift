// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.timeIntervalSinceReferenceDate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_timeIntervalSinceReferenceDate(_ r: Recorder) {
    let f: (NSDate) -> TimeInterval = { $0.timeIntervalSinceReferenceDate }
    _ = f
    r.record("compiled", true)
}
