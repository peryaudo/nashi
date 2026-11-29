// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.PrefetchStrategy.==(_:_:) compares two values of the type.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_PrefetchStrategy_equal(_ r: Recorder) {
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
    let equal: (Publishers.PrefetchStrategy, Publishers.PrefetchStrategy) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
