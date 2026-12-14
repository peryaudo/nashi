// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_data_for(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest) async throws {
        let _: (Data, URLResponse) = try await value.data(for: request)
    }
    _ = check
    r.record("compiled", true)
}
