// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.description(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_description_with(_ r: Recorder) {
    let f: (NSDate, Any?) -> String = { $0.description(with: $1) }
    _ = f
    r.record("compiled", true)
}
