// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Decode<Just<String>, Int, TextDecoder>(upstream:decoder:) builds with the generic arguments written (memo item K7).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Decode_init(_ r: Recorder) {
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
    let make: (Just<String>, TextDecoder) -> Publishers.Decode<Just<String>, Int, TextDecoder> = Publishers.Decode<Just<String>, Int, TextDecoder>.init(upstream:decoder:)
    let made = Publishers.Decode<Just<String>, Int, TextDecoder>(upstream: Just("7"), decoder: TextDecoder())
    _ = (make, made)
    r.record("compiles", true)
}
