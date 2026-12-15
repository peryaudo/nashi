// SPDX-License-Identifier: Apache-2.0
import Combine
import Foundation
import ProbeKit

// Spec memo D1 and D3.

func probe_Combine_URLSessionPublisher_compile_factories(_ r: Recorder) {
    func check(_ session: URLSession, url: URL, request: URLRequest) {
        let fromURL: URLSession.DataTaskPublisher = session.dataTaskPublisher(for: url)
        let fromRequest: URLSession.DataTaskPublisher = session.dataTaskPublisher(for: request)
        let storedURLRequest: URLRequest = fromURL.request
        let storedSession: URLSession = fromRequest.session
        _ = (storedURLRequest, storedSession)
    }
    _ = check
    r.record("compiles", true)
}
