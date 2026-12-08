// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_description_withLocale: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_description_withLocale(_ r: Recorder) {
    let f: (NSOrderedSet, Any?) -> String = { $0.description(withLocale: $1) }
    _ = f
    r.record("compiled", true)
}
