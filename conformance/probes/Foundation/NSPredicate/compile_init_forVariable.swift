// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forVariable:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forVariable(_ r: Recorder) {
    let _: (String) -> NSExpression = NSExpression.init(forVariable:)
    r.record("compiles", true)
}
