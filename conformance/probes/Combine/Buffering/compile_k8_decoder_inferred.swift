// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class of the probe conforms to TopLevelDecoder by declaring only decode(_:from:) with an inner name of its own beside the label from, and its Input is then String (memo item K8).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k8_decoder_inferred(_ r: Recorder) {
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
    final class Inferred: TopLevelDecoder {
        func decode<T: Decodable>(_ type: T.Type, from text: String) throws -> T {
            throw TheError.first
        }
    }
    let input: String.Type = Inferred.Input.self
    let decoded: Publishers.Decode<Just<String>, Int, Inferred> = Just("7").decode(type: Int.self, decoder: Inferred())
    _ = (input, decoded)
    r.record("compiles", true)
}
