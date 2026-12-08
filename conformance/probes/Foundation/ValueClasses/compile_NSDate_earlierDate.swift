// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.earlierDate(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_earlierDate(_ r: Recorder) {
    let f: (NSDate, Date) -> Date = { $0.earlierDate($1) }
    _ = f
    r.record("compiled", true)
}
