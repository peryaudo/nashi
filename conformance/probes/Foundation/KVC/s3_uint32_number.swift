// SPDX-License-Identifier: Apache-2.0
// S3: a UInt32 setter given numbers inside and outside its range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt32 = 5
}

func probe_Foundation_KVC_s3_uint32_number(_ r: Recorder) {
    let o = N()
    o.setValue(NSNumber(value: 3000000000), forKey: "v")
    r.record("from_3000000000", String(o.v))
    o.setValue(NSNumber(value: -1), forKey: "v")
    r.record("from_minus1", String(o.v))
    o.setValue(NSNumber(value: 4294967297), forKey: "v")
    r.record("from_4294967297", String(o.v))
}
