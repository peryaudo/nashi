// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Buffer.init(upstream:size:prefetch:whenFull:) takes the four labels in that order (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Buffer_init(_ r: Recorder) {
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
    let make: (Just<Int>, Int, Publishers.PrefetchStrategy, Publishers.BufferingStrategy<Never>) -> Publishers.Buffer<Just<Int>> = Publishers.Buffer<Just<Int>>.init(upstream:size:prefetch:whenFull:)
    let made = Publishers.Buffer(upstream: Just(7), size: 2, prefetch: .byRequest, whenFull: .dropOldest)
    _ = (make, made)
    r.record("compiles", true)
}
