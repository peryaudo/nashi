// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate:CustomDebugStringConvertible.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_CustomDebugStringConvertible<T: CustomDebugStringConvertible>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_CustomDebugStringConvertible(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_CustomDebugStringConvertible(NSCompoundPredicate.self)
    r.record("compiles", true)
}
