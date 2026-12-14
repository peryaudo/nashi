// SPDX-License-Identifier: Apache-2.0
// Spec memo NCpub / NCP.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_notification(_ r: Recorder) {
    func check(_ center: NotificationCenter, _ name: Notification.Name, _ sender: AnyObject) {
        func types<P: Publisher & Equatable>(_ value: P) where P.Output == Notification, P.Failure == Never {}
        let fromFactory: NotificationCenter.Publisher = center.publisher(for: name, object: sender)
        let direct = NotificationCenter.Publisher(center: center, name: name)
        let fields: (NotificationCenter, Notification.Name, AnyObject?) = (direct.center, direct.name, direct.object)
        direct.receive(subscriber: Subscribers.Sink<Notification, Never>(receiveCompletion: { _ in }, receiveValue: { _ in }))
        types(fromFactory)
        _ = (fields, direct == fromFactory)
    }
    _ = check
    r.record("compiles", true)
}
