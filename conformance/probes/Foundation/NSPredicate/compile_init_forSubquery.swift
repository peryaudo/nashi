// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forSubquery:usingIteratorVariable:predicate:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forSubquery(_ r: Recorder) {
    let _: (NSExpression, String, NSPredicate) -> NSExpression = NSExpression.init(forSubquery:usingIteratorVariable:predicate:)
    r.record("compiles", true)
}
