// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.description(withLocale:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_description_withLocale(_ r: Recorder) {
    let f: (NSSet, Any?) -> String = { $0.description(withLocale: $1) }
    _ = f
    r.record("compiled", true)
}
