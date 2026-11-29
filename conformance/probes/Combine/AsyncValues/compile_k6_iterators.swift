// SPDX-License-Identifier: Apache-2.0
// Compile probe: makeAsyncIterator() on a let constant of each structure; await next() without try gives Int? for the non-throwing iterator and try await next() gives Int? for the throwing one (memo item K6).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k6_iterators(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func plain() async -> Int? {
        let sequence = Just(7).values
        var iterator = sequence.makeAsyncIterator()
        let value: Int? = await iterator.next()
        return value
    }
    func throwing() async throws -> Int? {
        let sequence = PassthroughSubject<Int, TheError>().values
        var iterator = sequence.makeAsyncIterator()
        let value: Int? = try await iterator.next()
        return value
    }
    _ = (plain, throwing)
    r.record("compiles", true)
}
