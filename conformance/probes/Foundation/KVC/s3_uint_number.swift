// SPDX-License-Identifier: Apache-2.0
// S3: a UInt setter given numbers at and below the ends of its range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt = 5
}

func probe_Foundation_KVC_s3_uint_number(_ r: Recorder) {
    let o = N()
    o.setValue(NSNumber(value: UInt64.max), forKey: "v")
    r.record("from_max", String(o.v))
    o.setValue(NSNumber(value: -1), forKey: "v")
    r.record("from_minus1", String(o.v))
}
