// SPDX-License-Identifier: Apache-2.0
// Compile probe: buffer over a PassthroughSubject<Int, TheError> builds and has the type Publishers.Buffer<PassthroughSubject<Int, TheError>> (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k1_buffer_subject(_ r: Recorder) {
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
    let buffered: Publishers.Buffer<PassthroughSubject<Int, TheError>> = subject.buffer(size: 2, prefetch: .keepFull, whenFull: .dropNewest)
    _ = buffered
    r.record("compiles", true)
}
