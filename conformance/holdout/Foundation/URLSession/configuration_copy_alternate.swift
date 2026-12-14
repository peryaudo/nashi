// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_configuration_copy_alternate(_ r: Recorder) {
    let original = URLSessionConfiguration.ephemeral
    original.timeoutIntervalForRequest = 41
    original.httpAdditionalHeaders = ["X-Nashi": "original"]
    let copy = original.copy(with: nil) as! URLSessionConfiguration
    r.record("sameObject", original === copy)
    r.record("timeout", copy.timeoutIntervalForRequest)
    r.record("header", copy.httpAdditionalHeaders?["X-Nashi"] as? String)
    copy.timeoutIntervalForRequest = 2
    r.record("originalTimeout", original.timeoutIntervalForRequest)
}
