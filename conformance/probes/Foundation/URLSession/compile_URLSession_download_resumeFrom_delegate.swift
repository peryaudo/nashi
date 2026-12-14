// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_download_resumeFrom_delegate(_ r: Recorder) {
    func check(_ value: URLSession, _ resumeData: Data, _ delegate: (any URLSessionTaskDelegate)?) async throws {
        let _: (URL, URLResponse) = try await value.download(resumeFrom: resumeData, delegate: delegate)
    }
    _ = check
    r.record("compiled", true)
}
