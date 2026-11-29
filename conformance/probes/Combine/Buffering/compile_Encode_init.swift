// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Encode.init(upstream:encoder:) builds with a Just and the text encoder (memo item K6).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Encode_init(_ r: Recorder) {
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
    let make: (Just<Int>, TextEncoder) -> Publishers.Encode<Just<Int>, TextEncoder> = Publishers.Encode<Just<Int>, TextEncoder>.init(upstream:encoder:)
    let made = Publishers.Encode(upstream: Just(7), encoder: TextEncoder())
    _ = (make, made)
    r.record("compiles", true)
}
