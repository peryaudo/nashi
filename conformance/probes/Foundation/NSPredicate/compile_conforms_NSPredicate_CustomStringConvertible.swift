// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate:CustomStringConvertible.
import Foundation
import ProbeKit

private func require_compile_conforms_NSPredicate_CustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSPredicate_CustomStringConvertible(_ r: Recorder) {
    require_compile_conforms_NSPredicate_CustomStringConvertible(NSPredicate.self)
    r.record("compiles", true)
}
