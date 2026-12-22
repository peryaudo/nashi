// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u12.main") }
}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u12.async") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u12_observer_closure_released(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        for removing in [false, true] {
            weak var mainCaptured: Box?
            weak var asyncCaptured: Box?
            var mainToken: NotificationCenter.ObservationToken?
            var asyncToken: NotificationCenter.ObservationToken?
            autoreleasepool {
                let one = Box()
                let two = Box()
                mainCaptured = one
                asyncCaptured = two
                mainToken = center.addObserver(for: Mm.self) { _ in _ = one }
                asyncToken = center.addObserver(for: Am.self) { _ async in _ = two }
            }
            let key = removing ? "removed" : "dropped"
            r.record(key + "MainHeldBefore", mainCaptured != nil)
            r.record(key + "AsyncHeldBefore", asyncCaptured != nil)
            autoreleasepool {
                if removing {
                    if let token = mainToken { center.removeObserver(token) }
                    if let token = asyncToken { center.removeObserver(token) }
                } else {
                    mainToken = nil
                    asyncToken = nil
                }
            }
            ProbeRunLoop.run(for: 0.05)
            r.record(key + "MainReleased", mainCaptured == nil)
            r.record(key + "AsyncReleased", asyncCaptured == nil)
            withExtendedLifetime((mainToken, asyncToken)) {}
        }
    }
}
