// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate:CustomDebugStringConvertible.
import Foundation
import ProbeKit

private func require_compile_conforms_NSPredicate_CustomDebugStringConvertible<T: CustomDebugStringConvertible>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSPredicate_CustomDebugStringConvertible(_ r: Recorder) {
    require_compile_conforms_NSPredicate_CustomDebugStringConvertible(NSPredicate.self)
    r.record("compiles", true)
}
