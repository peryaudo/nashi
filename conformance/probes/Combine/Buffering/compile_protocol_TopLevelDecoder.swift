// SPDX-License-Identifier: Apache-2.0
// Compile probe: TopLevelDecoder is a protocol a class of the probe conforms to and that constrains a generic parameter.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_protocol_TopLevelDecoder(_ r: Recorder) {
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
    func needs<C: TopLevelDecoder>(_ coder: C) -> String {
        return "decoder"
    }
    _ = needs(TextDecoder())
    r.record("compiles", true)
}
