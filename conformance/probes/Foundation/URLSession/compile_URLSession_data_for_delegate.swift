// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_data_for_delegate(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest, _ delegate: (any URLSessionTaskDelegate)?) async throws {
        let _: (Data, URLResponse) = try await value.data(for: request, delegate: delegate)
    }
    _ = check
    r.record("compiled", true)
}
