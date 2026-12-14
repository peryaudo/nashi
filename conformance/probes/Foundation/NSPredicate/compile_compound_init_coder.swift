// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.init(coder:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compound_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> NSCompoundPredicate? = NSCompoundPredicate.init(coder:)
    r.record("compiles", true)
}
