// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forFunction:selectorName:arguments:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forFunction_selectorName(_ r: Recorder) {
    let _: (NSExpression, String, [Any]?) -> NSExpression = NSExpression.init(forFunction:selectorName:arguments:)
    r.record("compiles", true)
}
