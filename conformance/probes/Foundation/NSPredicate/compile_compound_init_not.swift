// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.init(notPredicateWithSubpredicate:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compound_init_not(_ r: Recorder) {
    let _: (NSPredicate) -> NSCompoundPredicate = NSCompoundPredicate.init(notPredicateWithSubpredicate:)
    r.record("compiles", true)
}
