// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.PrefetchStrategy is a type without generic parameters.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_type_PrefetchStrategy(_ r: Recorder) {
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
    let type: Publishers.PrefetchStrategy.Type = Publishers.PrefetchStrategy.self
    _ = type
    r.record("compiles", true)
}
