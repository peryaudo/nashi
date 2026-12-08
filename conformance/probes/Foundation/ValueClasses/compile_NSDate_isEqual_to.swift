// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.isEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_isEqual_to(_ r: Recorder) {
    let f: (NSDate, Date) -> Bool = { $0.isEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
