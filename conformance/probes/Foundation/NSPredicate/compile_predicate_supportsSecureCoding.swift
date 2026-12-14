// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_supportsSecureCoding(_ r: Recorder) {
    let _: () -> Bool = { NSPredicate.supportsSecureCoding }
    r.record("compiles", true)
}
