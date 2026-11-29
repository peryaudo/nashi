// SPDX-License-Identifier: Apache-2.0
// Compile probe: a switch over Publishers.PrefetchStrategy with its two cases and @unknown default builds; the oracle's build rejected the switch without it (memo item K4).
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_k4_switch_prefetch(_ r: Recorder) {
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
    func name(_ value: Publishers.PrefetchStrategy) -> String {
        switch value {
        case .byRequest: return "byRequest"
        case .keepFull: return "keepFull"
        @unknown default: return "unknown"
        }
    }
    _ = name(.keepFull)
    r.record("compiles", true)
}
