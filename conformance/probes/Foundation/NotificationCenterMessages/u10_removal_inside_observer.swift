// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

@available(iOS 26.0, *)
private final class Holder: @unchecked Sendable {
    var token: NotificationCenter.ObservationToken?
    var calls = 0
}

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u10.inside") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u10_removal_inside_observer(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let holder = Holder()
        holder.token = center.addObserver(for: Mm.self) { _ in
            holder.calls += 1
            if let token = holder.token { center.removeObserver(token) }
        }
        center.post(Mm())
        center.post(Mm())
        r.record("calls", holder.calls)
    }
}
