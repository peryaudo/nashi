// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.subpredicates.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_subpredicates(_ r: Recorder) {
    let _: (NSCompoundPredicate) -> [Any] = { $0.subpredicates }
    r.record("compiles", true)
}
