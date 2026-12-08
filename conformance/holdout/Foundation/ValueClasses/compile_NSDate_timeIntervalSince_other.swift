// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.timeIntervalSince(_:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_timeIntervalSince_other(_ r: Recorder) {
    let f: (NSDate) -> (Date) -> TimeInterval = NSDate.timeIntervalSince(_:)
    _ = f
    r.record("compiled", true)
}
