// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate:SendableMetatype.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_Sendable<T: SendableMetatype>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_Sendable(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_Sendable(NSCompoundPredicate.self)
    r.record("compiles", true)
}
