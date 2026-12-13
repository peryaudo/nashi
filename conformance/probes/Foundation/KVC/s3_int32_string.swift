// SPDX-License-Identifier: Apache-2.0
// S3: an Int32 setter given a string (one step short of the Int8 string setter).
import Foundation
import ProbeKit

private final class Ints: NSObject {
    @objc var i32: Int32 = 5
}

func probe_Foundation_KVC_s3_int32_string(_ r: Recorder) {
    let o = Ints()
    o.setValue("42" as NSString, forKey: "i32")
    r.record("i32_from_42", Int(o.i32))
}
