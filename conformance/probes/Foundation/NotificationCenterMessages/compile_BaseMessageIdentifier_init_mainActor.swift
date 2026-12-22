// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_BaseMessageIdentifier_init_mainActor(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { () -> NotificationCenter.BaseMessageIdentifier<Mm> in NotificationCenter.BaseMessageIdentifier<Mm>() }
        r.record("compiled", true)
    }
}
