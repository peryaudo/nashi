// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_MainActorMessage_Subject(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func subject<T: NotificationCenter.MainActorMessage>(_: T.Type) -> T.Subject.Type { T.Subject.self }
        let _: Box.Type = subject(Mm.self)
        r.record("compiled", true)
    }
}
