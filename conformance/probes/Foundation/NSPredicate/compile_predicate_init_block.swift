// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.init(block:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_init_block(_ r: Recorder) {
    let _: (@escaping (Any?, [String : Any]?) -> Bool) -> NSPredicate = NSPredicate.init(block:)
    r.record("compiles", true)
}
