// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_bridge_from_nserror(_ r: Recorder) {
    for domain in [NSURLErrorDomain, "Other"] {
        let source: any Error = NSError(domain: domain, code: -1001, userInfo: ["marker": "original"])
        let result = source as? URLError
        r.record(domain + ".code", result?.code.rawValue)
        r.record(domain + ".marker", result?.userInfo["marker"] as? String)
    }
}
