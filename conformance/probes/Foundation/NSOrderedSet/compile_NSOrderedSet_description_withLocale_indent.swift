// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_description_withLocale_indent: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_description_withLocale_indent(_ r: Recorder) {
    let f: (NSOrderedSet, Any?, Int) -> String = { $0.description(withLocale: $1, indent: $2) }
    _ = f
    r.record("compiled", true)
}
