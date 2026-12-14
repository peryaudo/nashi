// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forKeyPath:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forKeyPath_keyPath(_ r: Recorder) {
    let _: (KeyPath<String, Int>) -> NSExpression = { NSExpression(forKeyPath: $0) }
    r.record("compiles", true)
}
