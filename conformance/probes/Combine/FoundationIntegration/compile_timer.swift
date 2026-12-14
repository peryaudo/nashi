// SPDX-License-Identifier: Apache-2.0
// Spec memo Tpub / TP.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_compile_timer(_ r: Recorder) {
    func check(_ loop: RunLoop) {
        func types<P: ConnectablePublisher>(_ value: P) where P.Output == Date, P.Failure == Never {}
        let fromFactory: Timer.TimerPublisher = Timer.publish(every: 1, tolerance: nil, on: loop, in: .default, options: nil)
        let direct = Timer.TimerPublisher(interval: 1, runLoop: loop, mode: .default)
        let interval: TimeInterval = direct.interval
        let tolerance: TimeInterval? = direct.tolerance
        let source: RunLoop = direct.runLoop
        let mode: RunLoop.Mode = direct.mode
        let options: RunLoop.SchedulerOptions? = direct.options
        let connection: any Cancellable = direct.connect()
        direct.receive(subscriber: Subscribers.Sink<Date, Never>(receiveCompletion: { _ in }, receiveValue: { _ in }))
        types(fromFactory)
        _ = (interval, tolerance, source, mode, options, connection)
    }
    _ = check
    r.record("compiles", true)
}
