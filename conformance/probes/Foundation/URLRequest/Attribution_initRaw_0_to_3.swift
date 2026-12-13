// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_Attribution_initRaw_0_to_3(_ r: Recorder) {
    var out: [UInt?] = []
    for v in UInt(0)...3 { out.append(NSURLRequest.Attribution(rawValue: v)?.rawValue) }
    r.record("results", out)
}
