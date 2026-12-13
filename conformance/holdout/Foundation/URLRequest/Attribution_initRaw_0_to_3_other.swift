// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_Attribution_initRaw_0_to_3_other(_ r: Recorder) {
    var out: [Bool] = []
    for v in UInt(0)...3 { out.append(NSURLRequest.Attribution(rawValue: v) != nil) }
    r.record("present", out)
}
