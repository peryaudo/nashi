// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate:NSSecureCoding.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_NSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_NSSecureCoding(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_NSSecureCoding(NSCompoundPredicate.self)
    r.record("compiles", true)
}
