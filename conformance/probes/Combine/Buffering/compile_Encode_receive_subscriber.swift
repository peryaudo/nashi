// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Encode.receive(subscriber:) accepts a subscriber of the coder's output and the failure any Error.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Encode_receive_subscriber(_ r: Recorder) {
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
    let attach: (Publishers.Encode<PassthroughSubject<Int, TheError>, TextEncoder>, AnySubscriber<String, any Error>) -> Void = { publisher, subscriber in
        publisher.receive(subscriber: subscriber)
    }
    _ = attach
    r.record("compiles", true)
}
