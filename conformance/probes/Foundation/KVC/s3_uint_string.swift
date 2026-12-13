// SPDX-License-Identifier: Apache-2.0
// S3: a UInt setter given a string above the Int64 range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt = 5
}

func probe_Foundation_KVC_s3_uint_string(_ r: Recorder) {
    let o = N()
    o.setValue("10000000000000000000" as NSString, forKey: "v")
    r.record("stored", String(o.v))
}
