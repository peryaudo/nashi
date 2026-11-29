// SPDX-License-Identifier: Apache-2.0
// Compile probe: a variable of the type any TopLevelDecoder can hold the text decoder (memo item K9).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k9_existential_decoder(_ r: Recorder) {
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
    let decoder: any TopLevelDecoder = TextDecoder()
    _ = decoder
    r.record("compiles", true)
}
