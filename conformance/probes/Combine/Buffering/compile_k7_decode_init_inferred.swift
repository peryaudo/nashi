// SPDX-License-Identifier: Apache-2.0
// Compile probe: the initializer of Publishers.Decode builds without the generic arguments written when the result is assigned to a variable of the full type (memo item K7).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k7_decode_init_inferred(_ r: Recorder) {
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
    let made: Publishers.Decode<Just<String>, Int, TextDecoder> = Publishers.Decode(upstream: Just("7"), decoder: TextDecoder())
    _ = made
    r.record("compiles", true)
}
