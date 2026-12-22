// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_MainActorMessage_makeMessage(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        @MainActor func make<T: NotificationCenter.MainActorMessage>(_ n: Notification, _: T.Type) -> T? { T.makeMessage(n) }
        let _ = { @MainActor (n: Notification) -> Mm? in make(n, Mm.self) }
        r.record("compiled", true)
    }
}
