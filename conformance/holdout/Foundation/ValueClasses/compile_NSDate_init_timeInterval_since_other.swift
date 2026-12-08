// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(timeInterval:since:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_timeInterval_since_other(_ r: Recorder) {
    let f: (TimeInterval, Date) -> NSDate = NSDate.init(timeInterval:since:)
    _ = f
    r.record("compiled", true)
}
