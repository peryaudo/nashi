// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Decode is a generic structure over an Upstream, a Decodable Output, and a TopLevelDecoder Coder whose Input is the upstream's output.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_type_Decode(_ r: Recorder) {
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
    let type: Publishers.Decode<Just<String>, Int, TextDecoder>.Type = Publishers.Decode<Just<String>, Int, TextDecoder>.self
    let other: Publishers.Decode<PassthroughSubject<String, TheError>, String, TextDecoder>.Type = Publishers.Decode<PassthroughSubject<String, TheError>, String, TextDecoder>.self
    _ = (type, other)
    r.record("compiles", true)
}
