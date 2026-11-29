// SPDX-License-Identifier: Apache-2.0
// Compile probe: TopLevelDecoder.decode(_:from:) is a generic throwing method taking the type and the Input after the label from.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_TopLevelDecoder_decode(_ r: Recorder) {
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
    func run<C: TopLevelDecoder>(_ coder: C) throws -> Int where C.Input == String {
        return try coder.decode(Int.self, from: "7")
    }
    let direct: (TextDecoder, String) throws -> Int = { try $0.decode(Int.self, from: $1) }
    _ = (direct, run as (TextDecoder) throws -> Int)
    r.record("compiles", true)
}
