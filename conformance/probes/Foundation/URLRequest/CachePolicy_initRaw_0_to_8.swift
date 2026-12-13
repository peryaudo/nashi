// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_CachePolicy_initRaw_0_to_8(_ r: Recorder) {
    var out: [UInt?] = []
    for v in UInt(0)...8 { out.append(NSURLRequest.CachePolicy(rawValue: v)?.rawValue) }
    r.record("results", out)
}
