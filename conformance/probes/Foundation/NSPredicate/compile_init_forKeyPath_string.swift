// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forKeyPath:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forKeyPath_string(_ r: Recorder) {
    let _: (String) -> NSExpression = NSExpression.init(forKeyPath:)
    r.record("compiles", true)
}
