// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.BufferingStrategy is a generic enumeration over an error Failure.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_type_BufferingStrategy(_ r: Recorder) {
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
    let error: Publishers.BufferingStrategy<TheError>.Type = Publishers.BufferingStrategy<TheError>.self
    let never: Publishers.BufferingStrategy<Never>.Type = Publishers.BufferingStrategy<Never>.self
    _ = (error, never)
    r.record("compiles", true)
}
