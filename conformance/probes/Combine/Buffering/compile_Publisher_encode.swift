// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.encode(encoder:) over Just(7) has the type Publishers.Encode<Just<Int>, TextEncoder> (memo item K6).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Publisher_encode(_ r: Recorder) {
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
    let encoded: Publishers.Encode<Just<Int>, TextEncoder> = Just(7).encode(encoder: TextEncoder())
    let operation: (TextEncoder) -> Publishers.Encode<Just<Int>, TextEncoder> = Just(7).encode(encoder:)
    _ = (encoded, operation)
    r.record("compiles", true)
}
