// SPDX-License-Identifier: Apache-2.0
// S3: NSNumber 256 assigned to a computed Swift Bool property.
import Foundation
import ProbeKit


private final class B: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_bool_computed_number_256(_ r: Recorder) {
    let o = B()
    o.setValue(NSNumber(value: 256), forKey: "flag")
    r.record("from_256", o.stored)
}
