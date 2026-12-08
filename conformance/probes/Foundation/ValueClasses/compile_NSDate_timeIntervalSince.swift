// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.timeIntervalSince(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_timeIntervalSince(_ r: Recorder) {
    let f: (NSDate, Date) -> TimeInterval = { $0.timeIntervalSince($1) }
    _ = f
    r.record("compiled", true)
}
