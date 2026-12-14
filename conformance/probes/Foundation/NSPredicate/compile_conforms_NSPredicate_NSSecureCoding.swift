// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate:NSSecureCoding.
import Foundation
import ProbeKit

private func require_compile_conforms_NSPredicate_NSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSPredicate_NSSecureCoding(_ r: Recorder) {
    require_compile_conforms_NSPredicate_NSSecureCoding(NSPredicate.self)
    r.record("compiles", true)
}
