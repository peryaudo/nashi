// SPDX-License-Identifier: Apache-2.0
// S3: NSString assigned to a computed Swift Bool property.
import Foundation
import ProbeKit


private final class B: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_bool_computed(_ r: Recorder) {
    let o = B()
    o.setValue("YES" as NSString, forKey: "flag")
    r.record("from_YES", o.stored)
    o.setValue("no" as NSString, forKey: "flag")
    r.record("from_no", o.stored)
}
