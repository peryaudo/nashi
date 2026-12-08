// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(timeIntervalSinceReferenceDate:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_timeIntervalSinceReferenceDate(_ r: Recorder) {
    let f: (TimeInterval) -> NSDate = { NSDate(timeIntervalSinceReferenceDate: $0) }
    _ = f
    r.record("compiled", true)
}
