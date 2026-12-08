// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what String(reflecting:), interpolation and print write for a CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_forms(_ r: Recorder) {
    let x = CGFloat(0.1)
    var printed = ""
    print(x, to: &printed)
    var debugPrinted = ""
    debugPrint(x, to: &debugPrinted)
    r.record("describing", String(describing: x))
    r.record("reflecting", String(reflecting: x))
    r.record("interpolation", "<\(x)>")
    r.record("print", printed)
    r.record("debugPrint", debugPrinted)
}
