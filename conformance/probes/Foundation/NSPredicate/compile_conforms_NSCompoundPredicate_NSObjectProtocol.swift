// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate:NSObjectProtocol.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_NSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_NSObjectProtocol(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_NSObjectProtocol(NSCompoundPredicate.self)
    r.record("compiles", true)
}
