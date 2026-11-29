// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Decode<Just<String>, Int, TextDecoder>.Output, the generic parameter reached as a member, names Int (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k2_decode_output(_ r: Recorder) {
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
    let value: Publishers.Decode<Just<String>, Int, TextDecoder>.Output = 7
    let int: Int = value
    _ = int
    r.record("compiles", true)
}
