// SPDX-License-Identifier: Apache-2.0
// Compile probe: TopLevelEncoder.Output is an associated type that a conforming type names.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_TopLevelEncoder_Output(_ r: Recorder) {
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
    func output<C: TopLevelEncoder>(_ coder: C) -> C.Output.Type {
        return C.Output.self
    }
    let type: String.Type = output(TextEncoder())
    let alias: TextEncoder.Output = "<7>"
    _ = (type, alias)
    r.record("compiles", true)
}
