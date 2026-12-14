// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.init(format:argumentArray:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_init_format_argumentArray(_ r: Recorder) {
    let _: (String, [Any]?) -> NSPredicate = NSPredicate.init(format:argumentArray:)
    r.record("compiles", true)
}
