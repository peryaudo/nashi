// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forConstantValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forConstantValue(_ r: Recorder) {
    let _: (Any?) -> NSExpression = NSExpression.init(forConstantValue:)
    r.record("compiles", true)
}
