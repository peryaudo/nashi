// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_priority_constants(_ r: Recorder) {
    r.record("low", Double(URLSessionTask.lowPriority))
    r.record("default", Double(URLSessionTask.defaultPriority))
    r.record("high", Double(URLSessionTask.highPriority))
    r.record("unknownTransferSize", NSURLSessionTransferSizeUnknown)
}
