// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(timeIntervalSince1970:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_timeIntervalSince1970_other(_ r: Recorder) {
    let f: (TimeInterval) -> NSDate = NSDate.init(timeIntervalSince1970:)
    _ = f
    r.record("compiled", true)
}
