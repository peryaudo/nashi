// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.predicateFormat.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicateFormat(_ r: Recorder) {
    let _: (NSPredicate) -> String = { $0.predicateFormat }
    r.record("compiles", true)
}
