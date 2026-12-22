// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_post_mainActor_subject(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { @MainActor (c: NotificationCenter, s: Box) -> Void in c.post(Mm(), subject: s) }
        r.record("compiled", true)
    }
}
