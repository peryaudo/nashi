// SPDX-License-Identifier: Apache-2.0
// S3: a UInt setter given an object that answers unsignedLongLongValue.
import Foundation
import ProbeKit

private final class Source: NSObject {
    @objc var unsignedLongLongValue: UInt64 { 10_000_000_000_000_000_000 }
}

private final class N: NSObject {
    @objc var v: UInt = 5
}

func probe_Foundation_KVC_s3_uint_responder(_ r: Recorder) {
    let o = N()
    o.setValue(Source(), forKey: "v")
    r.record("stored", String(o.v))
}
