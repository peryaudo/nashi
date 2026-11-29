// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Buffer.Output is the output of the upstream (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Buffer_Output(_ r: Recorder) {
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
    let value: Publishers.Buffer<Just<Int>>.Output = 7
    let int: Int = value
    let type: String.Type = Publishers.Buffer<PassthroughSubject<String, TheError>>.Output.self
    _ = (int, type)
    r.record("compiles", true)
}
