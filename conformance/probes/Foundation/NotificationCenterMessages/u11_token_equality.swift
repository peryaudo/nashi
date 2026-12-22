// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u11") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u11_token_equality(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let first = center.addObserver(for: Mm.self) { _ in }
        let second = center.addObserver(for: Mm.self) { _ in }
        let copy = first
        r.record("copyEquals", copy == first)
        r.record("copyHashes", copy.hashValue == first.hashValue)
        r.record("twoRegistrationsEqual", first == second)
        r.record("setCount", Set([first, copy, second]).count)
        let one = NotificationCenter()
        let two = NotificationCenter()
        let onOne = one.addObserver(for: Mm.self) { _ in }
        let onTwo = two.addObserver(for: Mm.self) { _ in }
        r.record("firstOfTwoCentersEqual", onOne == onTwo)
        center.removeObserver(first)
        r.record("equalAfterRemoval", copy == first)
        center.removeObserver(second)
        one.removeObserver(onOne)
        two.removeObserver(onTwo)
    }
}
