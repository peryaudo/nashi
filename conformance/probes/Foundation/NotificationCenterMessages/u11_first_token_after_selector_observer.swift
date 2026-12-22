// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

private final class Target: NSObject, @unchecked Sendable {
    @objc func received(_ note: Notification) {}
}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u11.selector") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u11_first_token_after_selector_observer(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let used = NotificationCenter()
        let fresh = NotificationCenter()
        let target = Target()
        used.addObserver(target, selector: #selector(Target.received(_:)), name: Notification.Name("probe.NCM.u11.plainSelector"), object: nil)
        let onUsed = used.addObserver(for: Mm.self) { _ in }
        let onFresh = fresh.addObserver(for: Mm.self) { _ in }
        r.record("firstTypedTokensEqual", onUsed == onFresh)
        used.removeObserver(onUsed)
        fresh.removeObserver(onFresh)
        used.removeObserver(target)
        withExtendedLifetime(target) {}
    }
}
