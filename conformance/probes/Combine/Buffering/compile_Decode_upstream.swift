// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Decode.upstream is a property of the type Upstream.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Decode_upstream(_ r: Recorder) {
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
    let read: (Publishers.Decode<Just<String>, Int, TextDecoder>) -> Just<String> = { $0.upstream }
    _ = read
    r.record("compiles", true)
}
