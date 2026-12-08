// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(timeIntervalSinceReferenceDate:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_timeIntervalSinceReferenceDate_other(_ r: Recorder) {
    let f: (TimeInterval) -> NSDate = NSDate.init(timeIntervalSinceReferenceDate:)
    _ = f
    r.record("compiled", true)
}
