// SPDX-License-Identifier: Apache-2.0
// S3: a UInt16 setter given numbers, other inputs.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt16 = 9
}

func probe_Foundation_KVC_s3_uint16_number_other(_ r: Recorder) {
    let o = N()
    o.setValue(NSNumber(value: 65535), forKey: "v")
    r.record("from_65535", Int(o.v))
    o.setValue(NSNumber(value: -2), forKey: "v")
    r.record("from_minus2", Int(o.v))
    o.setValue(NSNumber(value: 70000), forKey: "v")
    r.record("from_70000", Int(o.v))
}
