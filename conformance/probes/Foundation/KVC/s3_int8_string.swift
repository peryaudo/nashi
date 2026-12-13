// SPDX-License-Identifier: Apache-2.0
// S3: an Int8 and a Bool setter given strings.
import Foundation
import ProbeKit

private final class Bytes: NSObject {
    @objc var i8: Int8 = 5
    @objc var b: Bool = false
}

func probe_Foundation_KVC_s3_int8_string(_ r: Recorder) {
    let o = Bytes()
    o.setValue("42" as NSString, forKey: "i8")
    r.record("i8_from_42", Int(o.i8))
    o.setValue("YES" as NSString, forKey: "b")
    r.record("b_from_YES", o.b)
    o.setValue("42" as NSString, forKey: "b")
    r.record("b_from_42", o.b)
}
