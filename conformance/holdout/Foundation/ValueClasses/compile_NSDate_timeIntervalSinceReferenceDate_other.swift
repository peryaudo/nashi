// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.timeIntervalSinceReferenceDate in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_timeIntervalSinceReferenceDate_other(_ r: Recorder) {
    let f: KeyPath<NSDate, TimeInterval> = \NSDate.timeIntervalSinceReferenceDate
    _ = f
    r.record("compiled", true)
}
