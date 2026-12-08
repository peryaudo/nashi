// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_forms_other(_ r: Recorder) {
    let x = CGFloat(1e100)
    var printed = ""
    print(x, to: &printed)
    r.record("describing", String(describing: x))
    r.record("reflecting", String(reflecting: x))
    r.record("interpolation", "<\(x)>")
    r.record("print", printed)
}
