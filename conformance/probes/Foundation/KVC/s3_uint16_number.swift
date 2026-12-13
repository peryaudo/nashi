// SPDX-License-Identifier: Apache-2.0
// S3: a UInt16 setter given numbers inside and outside its range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt16 = 5
}

func probe_Foundation_KVC_s3_uint16_number(_ r: Recorder) {
    let o = N()
    o.setValue(NSNumber(value: 40000), forKey: "v")
    r.record("from_40000", Int(o.v))
    o.setValue(NSNumber(value: -1), forKey: "v")
    r.record("from_minus1", Int(o.v))
    o.setValue(NSNumber(value: 65537), forKey: "v")
    r.record("from_65537", Int(o.v))
}
