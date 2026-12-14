// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSCompoundPredicate(_ r: Recorder) {
    let _: NSCompoundPredicate.Type = NSCompoundPredicate.self
    r.record("compiles", true)
}
