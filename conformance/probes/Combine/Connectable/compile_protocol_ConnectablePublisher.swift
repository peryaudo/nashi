// SPDX-License-Identifier: Apache-2.0
// Compile probe: ConnectablePublisher is a protocol with the primary associated types Output and Failure that inherits Publisher and that a structure of the probe can adopt by adding connect().
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_protocol_ConnectablePublisher(_ r: Recorder) {
    struct Mine: ConnectablePublisher {
        typealias Output = Int
        typealias Failure = Never
        func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Never {}
        func connect() -> any Cancellable {
            return AnyCancellable {}
        }
    }
    func connectable<P: ConnectablePublisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    connectable(Mine.self)
    func plain<P: Publisher>(_: P.Type) {}
    plain(Mine.self)
    func constrained(_ publisher: some ConnectablePublisher<Int, Never>) -> any Cancellable {
        return publisher.connect()
    }
    let erased: (Mine) -> any Cancellable = constrained
    _ = erased
    r.record("compiles", true)
}
