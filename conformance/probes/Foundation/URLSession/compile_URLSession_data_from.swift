// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_data_from(_ r: Recorder) {
    func check(_ value: URLSession, _ url: URL) async throws {
        let _: (Data, URLResponse) = try await value.data(from: url)
    }
    _ = check
    r.record("compiled", true)
}
