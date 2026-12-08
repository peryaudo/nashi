// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.compare(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_compare(_ r: Recorder) {
    let f: (NSDate, Date) -> ComparisonResult = { $0.compare($1) }
    _ = f
    r.record("compiled", true)
}
