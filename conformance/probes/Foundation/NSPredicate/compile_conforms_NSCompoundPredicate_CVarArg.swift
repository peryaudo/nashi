// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate:CVarArg.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_CVarArg<T: CVarArg>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_CVarArg(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_CVarArg(NSCompoundPredicate.self)
    r.record("compiles", true)
}
