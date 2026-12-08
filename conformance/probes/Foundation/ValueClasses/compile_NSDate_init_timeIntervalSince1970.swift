// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(timeIntervalSince1970:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_timeIntervalSince1970(_ r: Recorder) {
    let f: (TimeInterval) -> NSDate = { NSDate(timeIntervalSince1970: $0) }
    _ = f
    r.record("compiled", true)
}
