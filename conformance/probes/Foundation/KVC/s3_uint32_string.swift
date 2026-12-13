// SPDX-License-Identifier: Apache-2.0
// S3: a UInt32 setter given a string above the Int32 range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt32 = 5
}

func probe_Foundation_KVC_s3_uint32_string(_ r: Recorder) {
    let o = N()
    o.setValue("3000000000" as NSString, forKey: "v")
    r.record("stored", String(o.v))
}
