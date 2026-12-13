// SPDX-License-Identifier: Apache-2.0
// S3: a UInt8 setter given numbers inside and outside its range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt8 = 5
}

func probe_Foundation_KVC_s3_uint8_number(_ r: Recorder) {
    let o = N()
    o.setValue(NSNumber(value: 200), forKey: "v")
    r.record("from_200", Int(o.v))
    o.setValue(NSNumber(value: -1), forKey: "v")
    r.record("from_minus1", Int(o.v))
    o.setValue(NSNumber(value: 257), forKey: "v")
    r.record("from_257", Int(o.v))
}
