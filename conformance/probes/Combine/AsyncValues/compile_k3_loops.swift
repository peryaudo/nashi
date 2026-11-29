// SPDX-License-Identifier: Apache-2.0
// Compile probe: for await without try over values of Just(7), and for try await over values of a subject that can fail (memo item K3).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k3_loops(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func plain() async -> Int {
        var total = 0
        for await value in Just(7).values {
            total += value
        }
        return total
    }
    func failing(_ subject: PassthroughSubject<Int, TheError>) async throws -> Int {
        var total = 0
        for try await value in subject.values {
            total += value
        }
        return total
    }
    _ = (plain, failing)
    r.record("compiles", true)
}
