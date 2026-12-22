// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u12.life") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u12_center_and_subject_lifetimes(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        weak var weakCenter: NotificationCenter?
        var token: NotificationCenter.ObservationToken?
        autoreleasepool {
            let center = NotificationCenter()
            weakCenter = center
            token = center.addObserver(for: Mm.self) { _ in }
        }
        r.record("tokenKeepsCenter", weakCenter != nil)
        withExtendedLifetime(token) {}
        token = nil
        let center = NotificationCenter()
        weak var weakSubject: Box?
        var subjectToken: NotificationCenter.ObservationToken?
        autoreleasepool {
            let subject = Box()
            weakSubject = subject
            subjectToken = center.addObserver(of: subject, for: Mm.self) { _ in }
        }
        r.record("registrationKeepsSubject", weakSubject != nil)
        withExtendedLifetime(subjectToken) {}
    }
}
