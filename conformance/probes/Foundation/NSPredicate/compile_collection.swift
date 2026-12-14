// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.collection.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_collection(_ r: Recorder) {
    let _: (NSExpression) -> Any = { $0.collection }
    r.record("compiles", true)
}
