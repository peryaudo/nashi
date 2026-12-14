// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_configuration_default_identity(_ r: Recorder) {
    let first: URLSessionConfiguration = .default
    let second: URLSessionConfiguration = .default
    first.timeoutIntervalForRequest = 19
    r.record("sameObject", first === second)
    r.record("secondTimeout", second.timeoutIntervalForRequest)
}
