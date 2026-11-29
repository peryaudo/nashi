// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.buffer(size:prefetch:whenFull:) has the function type (Int, Publishers.PrefetchStrategy, Publishers.BufferingStrategy<Failure>) -> Publishers.Buffer<Self> (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Publisher_buffer(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    final class TextEncoder: TopLevelEncoder {
        typealias Output = String
        func encode<T: Encodable>(_ value: T) throws -> String {
            return "<\(String(describing: value))>"
        }
    }
    final class TextDecoder: TopLevelDecoder {
        typealias Input = String
        func decode<T: Decodable>(_ type: T.Type, from input: String) throws -> T {
            throw TheError.first
        }
    }
    let operation: (Int, Publishers.PrefetchStrategy, Publishers.BufferingStrategy<Never>) -> Publishers.Buffer<Just<Int>> = Just(7).buffer(size:prefetch:whenFull:)
    _ = operation
    r.record("compiles", true)
}
