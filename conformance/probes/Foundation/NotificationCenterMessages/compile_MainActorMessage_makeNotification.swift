// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_MainActorMessage_makeNotification(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        @MainActor func make<T: NotificationCenter.MainActorMessage>(_ m: T) -> Notification { T.makeNotification(m) }
        let _ = { @MainActor (m: Mm) -> Notification in make(m) }
        r.record("compiled", true)
    }
}
