// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate:NSCopying.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_NSCopying<T: NSCopying>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_NSCopying(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_NSCopying(NSCompoundPredicate.self)
    r.record("compiles", true)
}
