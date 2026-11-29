// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Encode is a generic structure over an Upstream with an Encodable output and a TopLevelEncoder Coder.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_type_Encode(_ r: Recorder) {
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
    let type: Publishers.Encode<Just<Int>, TextEncoder>.Type = Publishers.Encode<Just<Int>, TextEncoder>.self
    let subject: Publishers.Encode<PassthroughSubject<String, TheError>, TextEncoder>.Type = Publishers.Encode<PassthroughSubject<String, TheError>, TextEncoder>.self
    _ = (type, subject)
    r.record("compiles", true)
}
