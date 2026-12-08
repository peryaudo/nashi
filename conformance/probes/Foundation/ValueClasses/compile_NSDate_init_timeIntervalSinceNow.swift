// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(timeIntervalSinceNow:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_timeIntervalSinceNow(_ r: Recorder) {
    let f: (TimeInterval) -> NSDate = { NSDate(timeIntervalSinceNow: $0) }
    _ = f
    r.record("compiled", true)
}
