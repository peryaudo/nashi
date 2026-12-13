// SPDX-License-Identifier: Apache-2.0
// S3: a Int16 setter given an NSString.
import Foundation
import ProbeKit


private final class N: NSObject {
    @objc var v: Int16 = 5
}

func probe_Foundation_KVC_s3_i16_string(_ r: Recorder) {
    let o = N()
    o.setValue("42" as NSString, forKey: "v")
    r.record("from_42", Int(o.v))
}
