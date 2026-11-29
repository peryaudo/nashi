// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.PrefetchStrategy.hash(into:) feeds a Hasher.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_PrefetchStrategy_hash(_ r: Recorder) {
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
    var hasher = Hasher()
    Publishers.PrefetchStrategy.keepFull.hash(into: &hasher)
    let feed: (Publishers.PrefetchStrategy) -> (inout Hasher) -> Void = Publishers.PrefetchStrategy.hash(into:)
    _ = feed
    r.record("compiles", true)
}
