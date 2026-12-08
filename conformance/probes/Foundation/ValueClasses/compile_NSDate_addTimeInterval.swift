// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.addTimeInterval(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_addTimeInterval(_ r: Recorder) {
    let f: (NSDate, TimeInterval) -> Any = { $0.addTimeInterval($1) }
    _ = f
    r.record("compiled", true)
}
