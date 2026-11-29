// SPDX-License-Identifier: Apache-2.0
// Compile probe: TopLevelDecoder.Input is an associated type that a conforming type names.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_TopLevelDecoder_Input(_ r: Recorder) {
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
    func input<C: TopLevelDecoder>(_ coder: C) -> C.Input.Type {
        return C.Input.self
    }
    let type: String.Type = input(TextDecoder())
    let alias: TextDecoder.Input = "7"
    _ = (type, alias)
    r.record("compiles", true)
}
