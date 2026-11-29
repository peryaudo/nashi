// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Buffer is a generic structure over a publisher Upstream.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_type_Buffer(_ r: Recorder) {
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
    let just: Publishers.Buffer<Just<Int>>.Type = Publishers.Buffer<Just<Int>>.self
    let subject: Publishers.Buffer<PassthroughSubject<Int, TheError>>.Type = Publishers.Buffer<PassthroughSubject<Int, TheError>>.self
    _ = (just, subject)
    r.record("compiles", true)
}
