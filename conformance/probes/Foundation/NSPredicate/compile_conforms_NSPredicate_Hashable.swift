// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate:Hashable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSPredicate_Hashable<T: Hashable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSPredicate_Hashable(_ r: Recorder) {
    require_compile_conforms_NSPredicate_Hashable(NSPredicate.self)
    r.record("compiles", true)
}
