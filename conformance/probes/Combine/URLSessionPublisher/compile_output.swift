// SPDX-License-Identifier: Apache-2.0
import Combine
import Foundation
import ProbeKit

// Spec memo D2.

func probe_Combine_URLSessionPublisher_compile_output(_ r: Recorder) {
    func check(_ output: URLSession.DataTaskPublisher.Output,
               _ failure: URLSession.DataTaskPublisher.Failure) {
        let data: Data = output.data
        let response: URLResponse = output.response
        let error: URLError = failure
        _ = (data, response, error)
    }
    _ = check
    r.record("compiles", true)
}
