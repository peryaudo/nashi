// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Decode.Failure is any Error, also over an upstream that cannot fail (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Decode_Failure(_ r: Recorder) {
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
    let failure: (any Error).Type = Publishers.Decode<Just<String>, Int, TextDecoder>.Failure.self
    let other: (any Error).Type = Publishers.Decode<PassthroughSubject<String, TheError>, Int, TextDecoder>.Failure.self
    _ = (failure, other)
    r.record("compiles", true)
}
