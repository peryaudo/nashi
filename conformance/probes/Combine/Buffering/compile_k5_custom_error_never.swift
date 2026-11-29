// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.BufferingStrategy<Never>.customError can be written with a closure that does not return and given to buffer over a Just<Int> (memo item K5).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k5_custom_error_never(_ r: Recorder) {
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
    let strategy: Publishers.BufferingStrategy<Never> = .customError({ fatalError("never called") })
    let buffered = Just(7).buffer(size: 2, prefetch: .byRequest, whenFull: strategy)
    _ = buffered
    r.record("compiles", true)
}
