// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_NetworkServiceType_initRaw_0_to_12_other(_ r: Recorder) {
    var out: [Bool] = []
    for v in UInt(0)...12 { out.append(NSURLRequest.NetworkServiceType(rawValue: v) != nil) }
    r.record("present", out)
}
