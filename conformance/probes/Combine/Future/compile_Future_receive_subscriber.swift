// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future has receive(subscriber:) for a subscriber whose Input and Failure are the future's.
import Combine
import ProbeKit

func probe_Combine_Future_compile_Future_receive_subscriber(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let attach: (Future<Int, TheError>, AnySubscriber<Int, TheError>) -> Void = { future, subscriber in
        future.receive(subscriber: subscriber)
    }
    _ = attach
    r.record("compiles", true)
}
