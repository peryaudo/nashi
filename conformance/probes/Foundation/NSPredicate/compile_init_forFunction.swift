// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forFunction:arguments:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forFunction(_ r: Recorder) {
    let _: (String, [Any]) -> NSExpression = NSExpression.init(forFunction:arguments:)
    r.record("compiles", true)
}
