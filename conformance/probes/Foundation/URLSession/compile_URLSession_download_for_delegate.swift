// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_download_for_delegate(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest, _ delegate: (any URLSessionTaskDelegate)?) async throws {
        let _: (URL, URLResponse) = try await value.download(for: request, delegate: delegate)
    }
    _ = check
    r.record("compiled", true)
}
