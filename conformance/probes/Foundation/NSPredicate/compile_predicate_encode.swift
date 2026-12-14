// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.encode(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_encode(_ r: Recorder) {
    let _: (NSPredicate) -> (NSCoder) -> Void = NSPredicate.encode(with:)
    r.record("compiles", true)
}
