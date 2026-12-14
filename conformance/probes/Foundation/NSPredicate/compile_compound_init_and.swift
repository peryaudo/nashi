// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.init(andPredicateWithSubpredicates:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compound_init_and(_ r: Recorder) {
    let _: ([NSPredicate]) -> NSCompoundPredicate = NSCompoundPredicate.init(andPredicateWithSubpredicates:)
    r.record("compiles", true)
}
