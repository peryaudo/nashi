// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Buffer.Failure is the failure of the upstream, Never for a Just and the error for a subject (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Buffer_Failure(_ r: Recorder) {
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
    let never: Never.Type = Publishers.Buffer<Just<Int>>.Failure.self
    let error: TheError.Type = Publishers.Buffer<PassthroughSubject<Int, TheError>>.Failure.self
    _ = (never, error)
    r.record("compiles", true)
}
