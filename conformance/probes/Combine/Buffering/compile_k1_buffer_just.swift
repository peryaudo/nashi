// SPDX-License-Identifier: Apache-2.0
// Compile probe: buffer over a Just<Int> builds with keepFull and dropNewest and has the type Publishers.Buffer<Just<Int>> (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k1_buffer_just(_ r: Recorder) {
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
    let buffered: Publishers.Buffer<Just<Int>> = Just(7).buffer(size: 2, prefetch: .keepFull, whenFull: .dropNewest)
    _ = buffered
    r.record("compiles", true)
}
