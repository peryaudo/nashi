// SPDX-License-Identifier: Apache-2.0
// S3: fractional numbers assigned to a computed Swift Bool property.
import Foundation
import ProbeKit

private final class B: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_bool_computed_number_fraction(_ r: Recorder) {
    let o = B()
    o.stored = false
    o.setValue(NSNumber(value: 0.5), forKey: "flag")
    r.record("half", o.stored)
    o.stored = false
    o.setValue(NSNumber(value: 1e-300), forKey: "flag")
    r.record("tiny", o.stored)
    o.stored = false
    o.setValue(NSNumber(value: -0.5), forKey: "flag")
    r.record("neg_half", o.stored)
}
