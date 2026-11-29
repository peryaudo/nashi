// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Encode.Output is the Output of the coder (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Encode_Output(_ r: Recorder) {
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
    let value: Publishers.Encode<Just<Int>, TextEncoder>.Output = "<7>"
    let text: String = value
    _ = text
    r.record("compiles", true)
}
