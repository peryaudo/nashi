// SPDX-License-Identifier: Apache-2.0
// S3: a Double setter given a string.
import Foundation
import ProbeKit

private final class N: NSObject {
    @objc var v: Double = 5
}

func probe_Foundation_KVC_s3_double_string(_ r: Recorder) {
    let o = N()
    o.setValue("-0.125" as NSString, forKey: "v")
    r.record("stored", o.v)
}
