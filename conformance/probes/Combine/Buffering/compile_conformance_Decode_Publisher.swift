// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Decode conforms to Publisher with its Output parameter and the failure any Error.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_conformance_Decode_Publisher(_ r: Recorder) {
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
    func needs<P: Publisher>(_ type: P.Type) -> String where P.Output == Int, P.Failure == any Error {
        return "publisher"
    }
    _ = needs(Publishers.Decode<PassthroughSubject<String, TheError>, Int, TextDecoder>.self)
    r.record("compiles", true)
}
