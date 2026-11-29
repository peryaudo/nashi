// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Encode conforms to Publisher with the coder's output and the failure any Error.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_conformance_Encode_Publisher(_ r: Recorder) {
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
    func needs<P: Publisher>(_ type: P.Type) -> String where P.Output == String, P.Failure == any Error {
        return "publisher"
    }
    _ = needs(Publishers.Encode<PassthroughSubject<Int, TheError>, TextEncoder>.self)
    r.record("compiles", true)
}
