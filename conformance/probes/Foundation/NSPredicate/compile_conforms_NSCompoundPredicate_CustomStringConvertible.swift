// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate:CustomStringConvertible.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_CustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_CustomStringConvertible(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_CustomStringConvertible(NSCompoundPredicate.self)
    r.record("compiles", true)
}
