// SPDX-License-Identifier: Apache-2.0
// S3: an Int16 setter given numbers inside and outside its range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: Int16 = 5
}

func probe_Foundation_KVC_s3_int16_number(_ r: Recorder) {
    let o = N()
    o.setValue(NSNumber(value: -300), forKey: "v")
    r.record("from_minus300", Int(o.v))
    o.setValue(NSNumber(value: 40000), forKey: "v")
    r.record("from_40000", Int(o.v))
    o.setValue(NSNumber(value: 65537), forKey: "v")
    r.record("from_65537", Int(o.v))
}
