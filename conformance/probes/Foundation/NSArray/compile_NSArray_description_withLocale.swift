// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.description(withLocale:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_description_withLocale(_ r: Recorder) {
    let f: (NSArray, Any?) -> String = { $0.description(withLocale: $1) }
    _ = f
    r.record("compiled", true)
}
