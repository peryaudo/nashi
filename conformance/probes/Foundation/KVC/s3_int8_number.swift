// SPDX-License-Identifier: Apache-2.0
// S3: an Int8 setter given numbers inside and outside its range.
import Foundation
import ProbeKit

private final class Bytes: NSObject {
    @objc var i8: Int8 = 5
}

func probe_Foundation_KVC_s3_int8_number(_ r: Recorder) {
    let o = Bytes()
    o.setValue(NSNumber(value: 100), forKey: "i8")
    r.record("from_100", Int(o.i8))
    o.setValue(NSNumber(value: -7), forKey: "i8")
    r.record("from_minus7", Int(o.i8))
    o.setValue(NSNumber(value: 256), forKey: "i8")
    r.record("from_256", Int(o.i8))
}
