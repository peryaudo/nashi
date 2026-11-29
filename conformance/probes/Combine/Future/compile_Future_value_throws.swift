// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future.value of a future that can fail is read with try await and gives Output (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Future_compile_Future_value_throws(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func read(_ future: Future<Int, TheError>) async throws -> Int {
        let value: Int = try await future.value
        return value
    }
    _ = read
    r.record("compiles", true)
}
