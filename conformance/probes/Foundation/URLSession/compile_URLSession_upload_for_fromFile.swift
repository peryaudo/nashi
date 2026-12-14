// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_upload_for_fromFile(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest, _ fileURL: URL) async throws {
        let _: (Data, URLResponse) = try await value.upload(for: request, fromFile: fileURL)
    }
    _ = check
    r.record("compiled", true)
}
