// SPDX-License-Identifier: Apache-2.0
// Compile probe: operators of AsyncSequence on the two structures: contains without try, map and prefix looped over with for await without try, and first(where:) with try (memo item K8).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k8_operators(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func plain() async -> Int {
        var total = 0
        let has: Bool = await Just(7).values.contains(7)
        if has {
            total += 1
        }
        for await value in Just(7).values.map({ $0 * 2 }) {
            total += value
        }
        for await value in Just(7).values.prefix(1) {
            total += value
        }
        return total
    }
    func failing(_ subject: PassthroughSubject<Int, TheError>) async throws -> Int? {
        return try await subject.values.first(where: { $0 > 0 })
    }
    _ = (plain, failing)
    r.record("compiles", true)
}
