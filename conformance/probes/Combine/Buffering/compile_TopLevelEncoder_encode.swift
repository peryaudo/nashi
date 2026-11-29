// SPDX-License-Identifier: Apache-2.0
// Compile probe: TopLevelEncoder.encode(_:) is a generic throwing method that returns the Output.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_TopLevelEncoder_encode(_ r: Recorder) {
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
    func run<C: TopLevelEncoder>(_ coder: C) throws -> C.Output {
        return try coder.encode(7)
    }
    let direct: (TextEncoder, Int) throws -> String = { try $0.encode($1) }
    _ = (direct, run as (TextEncoder) throws -> String)
    r.record("compiles", true)
}
