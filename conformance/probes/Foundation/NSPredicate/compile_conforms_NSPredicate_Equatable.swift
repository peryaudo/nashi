// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate:Equatable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSPredicate_Equatable<T: Equatable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSPredicate_Equatable(_ r: Recorder) {
    require_compile_conforms_NSPredicate_Equatable(NSPredicate.self)
    r.record("compiles", true)
}
