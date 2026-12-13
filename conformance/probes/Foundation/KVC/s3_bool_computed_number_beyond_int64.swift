// SPDX-License-Identifier: Apache-2.0
// S3: magnitudes beyond Int64 assigned to a computed Swift Bool property.
import Foundation
import ProbeKit

private final class B: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_bool_computed_number_beyond_int64(_ r: Recorder) {
    let o = B()
    o.stored = false
    o.setValue(NSNumber(value: 9.3e18), forKey: "flag")
    r.record("two63", o.stored)
    o.stored = false
    o.setValue(NSNumber(value: 1.8446744073709552e19), forKey: "flag")
    r.record("two64", o.stored)
    o.stored = false
    o.setValue(NSNumber(value: 1e30), forKey: "flag")
    r.record("big", o.stored)
}
