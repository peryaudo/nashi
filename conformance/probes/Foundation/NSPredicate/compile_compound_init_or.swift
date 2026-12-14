// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.init(orPredicateWithSubpredicates:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compound_init_or(_ r: Recorder) {
    let _: ([NSPredicate]) -> NSCompoundPredicate = NSCompoundPredicate.init(orPredicateWithSubpredicates:)
    r.record("compiles", true)
}
