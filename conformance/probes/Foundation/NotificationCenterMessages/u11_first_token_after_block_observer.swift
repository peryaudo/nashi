// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u11.block") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u11_first_token_after_block_observer(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let used = NotificationCenter()
        let fresh = NotificationCenter()
        let block = used.addObserver(forName: Notification.Name("probe.NCM.u11.plain"), object: nil, queue: nil) { _ in }
        let onUsed = used.addObserver(for: Mm.self) { _ in }
        let onFresh = fresh.addObserver(for: Mm.self) { _ in }
        r.record("firstTypedTokensEqual", onUsed == onFresh)
        used.removeObserver(onUsed)
        fresh.removeObserver(onFresh)
        used.removeObserver(block)
    }
}
