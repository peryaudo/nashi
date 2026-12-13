// SPDX-License-Identifier: Apache-2.0
// S3: a Float setter given a string.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: Float = 5
}

func probe_Foundation_KVC_s3_float_string(_ r: Recorder) {
    let o = N()
    o.setValue("2.25" as NSString, forKey: "v")
    r.record("stored", Double(o.v))
}
