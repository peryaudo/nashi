// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class of the probe conforms to TopLevelEncoder by declaring only encode(_:) returning String, and its Output is then String (memo item K8).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k8_encoder_inferred(_ r: Recorder) {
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
    final class Inferred: TopLevelEncoder {
        func encode<T: Encodable>(_ value: T) throws -> String {
            return String(describing: value)
        }
    }
    let output: String.Type = Inferred.Output.self
    let encoded: Publishers.Encode<Just<Int>, Inferred> = Just(7).encode(encoder: Inferred())
    _ = (output, encoded)
    r.record("compiles", true)
}
