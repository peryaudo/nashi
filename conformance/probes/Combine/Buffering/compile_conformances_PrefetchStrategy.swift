// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.PrefetchStrategy conforms to Equatable and Hashable.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_conformances_PrefetchStrategy(_ r: Recorder) {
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
    func equatable<T: Equatable>(_ type: T.Type) -> String {
        return "equatable"
    }
    func hashable<T: Hashable>(_ type: T.Type) -> String {
        return "hashable"
    }
    _ = (equatable(Publishers.PrefetchStrategy.self), hashable(Publishers.PrefetchStrategy.self))
    r.record("compiles", true)
}
