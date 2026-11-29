// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Buffer.whenFull is a property of the type Publishers.BufferingStrategy over the failure of the structure.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Buffer_whenFull(_ r: Recorder) {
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
    let read: (Publishers.Buffer<PassthroughSubject<Int, TheError>>) -> Publishers.BufferingStrategy<TheError> = { $0.whenFull }
    let never: (Publishers.Buffer<Just<Int>>) -> Publishers.BufferingStrategy<Never> = { $0.whenFull }
    _ = (read, never)
    r.record("compiles", true)
}
