// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.copy(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_copy(_ r: Recorder) {
    let _: (NSPredicate) -> (NSZone?) -> Any = NSPredicate.copy(with:)
    r.record("compiles", true)
}
