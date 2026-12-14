// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.init(coder:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> NSPredicate? = NSPredicate.init(coder:)
    r.record("compiles", true)
}
