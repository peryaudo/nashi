// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.init(value:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_init_value(_ r: Recorder) {
    let _: (Bool) -> NSPredicate = NSPredicate.init(value:)
    r.record("compiles", true)
}
