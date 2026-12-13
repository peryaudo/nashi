// SPDX-License-Identifier: Apache-2.0
// S3: a UInt32 setter given text above the UInt32 range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt32 = 5
}

func probe_Foundation_KVC_s3_uint32_string_above_range(_ r: Recorder) {
    let o = N()
    o.setValue("5000000000" as NSString, forKey: "v")
    r.record("stored", String(o.v))
}
