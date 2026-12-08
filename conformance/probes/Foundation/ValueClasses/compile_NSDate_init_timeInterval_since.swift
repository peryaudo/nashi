// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(timeInterval:since:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_timeInterval_since(_ r: Recorder) {
    let f: (TimeInterval, Date) -> NSDate = { NSDate(timeInterval: $0, since: $1) }
    _ = f
    r.record("compiled", true)
}
