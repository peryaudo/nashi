// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Decode.receive(subscriber:) accepts a subscriber of its Output and the failure any Error.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Decode_receive_subscriber(_ r: Recorder) {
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
    let attach: (Publishers.Decode<PassthroughSubject<String, TheError>, Int, TextDecoder>, AnySubscriber<Int, any Error>) -> Void = { publisher, subscriber in
        publisher.receive(subscriber: subscriber)
    }
    _ = attach
    r.record("compiles", true)
}
