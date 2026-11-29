// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode, decode, buffer, and eraseToAnyPublisher chain without a type written and give AnyPublisher<Int, any Error> (memo item K11).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k11_chain(_ r: Recorder) {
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
    final class BracketDecoder: TopLevelDecoder {
        typealias Input = String
        func decode<T: Decodable>(_ type: T.Type, from input: String) throws -> T {
            throw TheError.first
        }
    }
    let chain: AnyPublisher<Int, any Error> = Just(7).encode(encoder: TextEncoder()).decode(type: Int.self, decoder: BracketDecoder()).buffer(size: 1, prefetch: .byRequest, whenFull: .dropOldest).eraseToAnyPublisher()
    _ = chain
    r.record("compiles", true)
}
