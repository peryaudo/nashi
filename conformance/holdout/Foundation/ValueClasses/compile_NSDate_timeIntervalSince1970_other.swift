// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.timeIntervalSince1970 in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_timeIntervalSince1970_other(_ r: Recorder) {
    let f: KeyPath<NSDate, TimeInterval> = \NSDate.timeIntervalSince1970
    _ = f
    r.record("compiled", true)
}
