// SPDX-License-Identifier: Apache-2.0
// S3: a UInt32 setter given text just above the range.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: UInt32 = 5
}

func probe_Foundation_KVC_s3_uint32_string_above_range_other(_ r: Recorder) {
    let o = N()
    o.setValue("4294967296" as NSString, forKey: "v")
    r.record("stored", String(o.v))
}
