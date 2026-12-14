// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forAggregate:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forAggregate(_ r: Recorder) {
    let _: ([NSExpression]) -> NSExpression = NSExpression.init(forAggregate:)
    r.record("compiles", true)
}
