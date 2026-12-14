// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compound_supportsSecureCoding(_ r: Recorder) {
    let _: () -> Bool = { NSCompoundPredicate.supportsSecureCoding }
    r.record("compiles", true)
}
