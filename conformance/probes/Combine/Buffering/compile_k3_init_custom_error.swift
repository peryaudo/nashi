// SPDX-License-Identifier: Apache-2.0
// Compile probe: the whenFull argument of the initializer of Publishers.Buffer can be written .customError with a trailing closure returning the error (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k3_init_custom_error(_ r: Recorder) {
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
    let subject = PassthroughSubject<Int, TheError>()
    let made = Publishers.Buffer(upstream: subject, size: 2, prefetch: .keepFull, whenFull: .customError { TheError.second })
    _ = made
    r.record("compiles", true)
}
