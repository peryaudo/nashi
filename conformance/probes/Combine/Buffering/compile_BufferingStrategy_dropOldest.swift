// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.BufferingStrategy.dropOldest is a case without payload.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_BufferingStrategy_dropOldest(_ r: Recorder) {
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
    let value: Publishers.BufferingStrategy<TheError> = .dropOldest
    _ = value
    r.record("compiles", true)
}
