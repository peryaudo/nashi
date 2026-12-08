// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.range(of:options:in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_range_of_options_in(_ r: Recorder) {
    let f: (NSData, Data, NSData.SearchOptions, NSRange) -> NSRange = { $0.range(of: $1, options: $2, in: $3) }
    _ = f
    r.record("compiled", true)
}
