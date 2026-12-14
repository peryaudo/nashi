// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_upload_for_from_delegate(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest, _ bodyData: Data, _ delegate: (any URLSessionTaskDelegate)?) async throws {
        let _: (Data, URLResponse) = try await value.upload(for: request, from: bodyData, delegate: delegate)
    }
    _ = check
    r.record("compiled", true)
}
