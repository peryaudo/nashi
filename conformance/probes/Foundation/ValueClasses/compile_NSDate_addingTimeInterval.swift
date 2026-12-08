// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.addingTimeInterval(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_addingTimeInterval(_ r: Recorder) {
    let f: (NSDate, TimeInterval) -> NSDate = { $0.addingTimeInterval($1) }
    _ = f
    r.record("compiled", true)
}
