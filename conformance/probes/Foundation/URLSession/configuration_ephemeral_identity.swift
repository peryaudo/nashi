// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_configuration_ephemeral_identity(_ r: Recorder) {
    let first: URLSessionConfiguration = .ephemeral
    let second: URLSessionConfiguration = .ephemeral
    first.timeoutIntervalForRequest = 19
    r.record("sameObject", first === second)
    r.record("secondTimeout", second.timeoutIntervalForRequest)
}
