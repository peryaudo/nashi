// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Buffer.receive(subscriber:) accepts a subscriber of the upstream's output and failure.
import Combine
import ProbeKit

func probe_Combine_Buffering_compile_Buffer_receive_subscriber(_ r: Recorder) {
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
    let attach: (Publishers.Buffer<PassthroughSubject<Int, TheError>>, AnySubscriber<Int, TheError>) -> Void = { publisher, subscriber in
        publisher.receive(subscriber: subscriber)
    }
    _ = attach
    r.record("compiles", true)
}
