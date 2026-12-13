// SPDX-License-Identifier: Apache-2.0
// S3: positive and negative infinity assigned to a computed Swift Bool property.
import Foundation
import ProbeKit

private final class B: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_bool_computed_number_infinity(_ r: Recorder) {
    let o = B()
    o.stored = false
    o.setValue(NSNumber(value: Double.infinity), forKey: "flag")
    r.record("pos", o.stored)
    o.stored = false
    o.setValue(NSNumber(value: -Double.infinity), forKey: "flag")
    r.record("neg", o.stored)
}
