// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Buffer.prefetch is a property of the type Publishers.PrefetchStrategy.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Buffer_prefetch(_ r: Recorder) {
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
    let read: (Publishers.Buffer<Just<Int>>) -> Publishers.PrefetchStrategy = { $0.prefetch }
    _ = read
    r.record("compiles", true)
}
