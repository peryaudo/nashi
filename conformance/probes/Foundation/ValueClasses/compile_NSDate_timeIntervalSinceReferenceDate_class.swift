// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.timeIntervalSinceReferenceDate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_timeIntervalSinceReferenceDate_class(_ r: Recorder) {
    let f: () -> TimeInterval = { NSDate.timeIntervalSinceReferenceDate }
    _ = f
    r.record("compiled", true)
}
