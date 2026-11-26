// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a sink that is still alive lets go of its closures once it received a completion.
// The public set observes the same behavior with other inputs in sink_releases_closures_after_completion.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_releases_closures_after_failure(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sn: Subscription {
        let log: Log
        let name: String
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func request(_ demand: Subscribers.Demand) {
            log.events.append("\(name) request \(demand.max.map { String($0) } ?? "unlimited")")
        }
        func cancel() {
            log.events.append("\(name) cancel")
        }
    }
    struct Failed: Error, Equatable {
        var code: Int
    }
    final class Token {}
    let log = Log()
    weak var weakToken: Token?
    func make() -> Subscribers.Sink<Int, Failed> {
        let token = Token()
        weakToken = token
        return Subscribers.Sink<Int, Failed>(receiveCompletion: { _ in _ = token }, receiveValue: { _ in _ = token })
    }
    let sink = make()
    sink.receive(subscription: Sn(log, "subscription"))
    r.record("alive before", weakToken != nil)
    sink.receive(completion: .failure(Failed(code: 6)))
    r.record("alive after", weakToken != nil)
    withExtendedLifetime(sink) {}
}
