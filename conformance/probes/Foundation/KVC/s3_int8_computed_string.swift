// SPDX-License-Identifier: Apache-2.0
// S3: NSString assigned to a computed Swift Int8 property, alone in its process.
import Foundation
import ProbeKit


private final class B: NSObject {
    var stored: Int8 = 5
    @objc var i8: Int8 {
        get { stored }
        set { stored = newValue }
    }
}

func probe_Foundation_KVC_s3_int8_computed_string(_ r: Recorder) {
    let o = B()
    o.setValue("42", forKey: "i8")
    r.record("stored", Int(o.stored))
}
