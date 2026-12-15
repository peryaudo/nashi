// SPDX-License-Identifier: Apache-2.0
import Combine
import Foundation
import ProbeKit

// Spec memo D2 and D4.

func probe_Combine_URLSessionPublisher_compile_receive(_ r: Recorder) {
    func check(_ request: URLRequest, _ session: URLSession) {
        func acceptsPublisher<P: Publisher>(_ publisher: P)
        where P.Output == (data: Data, response: URLResponse), P.Failure == URLError {}
        func acceptsSendable<T: Sendable>(_ value: T) {}

        let publisher = URLSession.DataTaskPublisher(request: request, session: session)
        acceptsPublisher(publisher)
        acceptsSendable(publisher)
        publisher.receive(subscriber: Subscribers.Sink<URLSession.DataTaskPublisher.Output, URLError>(
            receiveCompletion: { _ in }, receiveValue: { _ in }))
    }
    _ = check
    r.record("compiles", true)
}
