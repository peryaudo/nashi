// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.BufferingStrategy.customError(_:) is a case whose payload is a closure without parameters that returns the Failure.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_BufferingStrategy_customError(_ r: Recorder) {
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
    let make: (@escaping () -> TheError) -> Publishers.BufferingStrategy<TheError> = Publishers.BufferingStrategy<TheError>.customError
    let value: Publishers.BufferingStrategy<TheError> = .customError({ TheError.second })
    _ = (make, value)
    r.record("compiles", true)
}
