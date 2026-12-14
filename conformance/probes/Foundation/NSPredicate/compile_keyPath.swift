// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.keyPath.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_keyPath(_ r: Recorder) {
    let _: (NSExpression) -> String = { $0.keyPath }
    r.record("compiles", true)
}
