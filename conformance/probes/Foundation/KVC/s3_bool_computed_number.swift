// SPDX-License-Identifier: Apache-2.0
// S3: NSNumber assigned to a computed Swift Bool property (one step short of the string case).
import Foundation
import ProbeKit


private final class B: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_bool_computed_number(_ r: Recorder) {
    let o = B()
    o.setValue(NSNumber(value: 1), forKey: "flag")
    r.record("from_1", o.stored)
    o.setValue(NSNumber(value: 0), forKey: "flag")
    r.record("from_0", o.stored)
}
