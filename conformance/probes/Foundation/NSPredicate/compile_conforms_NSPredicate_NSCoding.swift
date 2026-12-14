// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate:NSCoding.
import Foundation
import ProbeKit

private func require_compile_conforms_NSPredicate_NSCoding<T: NSCoding>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSPredicate_NSCoding(_ r: Recorder) {
    require_compile_conforms_NSPredicate_NSCoding(NSPredicate.self)
    r.record("compiles", true)
}
