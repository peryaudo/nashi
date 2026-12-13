// SPDX-License-Identifier: Apache-2.0
// S3: negative zero assigned to a computed Swift Bool property.
import Foundation
import ProbeKit

private final class B: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_bool_computed_number_negative_zero(_ r: Recorder) {
    let o = B()
    o.stored = false
    o.setValue(NSNumber(value: -0.0), forKey: "flag")
    r.record("neg_zero", o.stored)
}
