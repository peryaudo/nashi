// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate:NSObjectProtocol.
import Foundation
import ProbeKit

private func require_compile_conforms_NSPredicate_NSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSPredicate_NSObjectProtocol(_ r: Recorder) {
    require_compile_conforms_NSPredicate_NSObjectProtocol(NSPredicate.self)
    r.record("compiles", true)
}
