// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.decode(type:decoder:) over Just("7") has the type Publishers.Decode<Just<String>, Int, TextDecoder> (memo item K7).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Publisher_decode(_ r: Recorder) {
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
    let decoded: Publishers.Decode<Just<String>, Int, TextDecoder> = Just("7").decode(type: Int.self, decoder: TextDecoder())
    let operation: (Int.Type, TextDecoder) -> Publishers.Decode<Just<String>, Int, TextDecoder> = Just("7").decode(type:decoder:)
    _ = (decoded, operation)
    r.record("compiles", true)
}
