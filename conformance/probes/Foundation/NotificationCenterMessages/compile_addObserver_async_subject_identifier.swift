// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_addObserver_async_subject_identifier(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { (c: NotificationCenter, s: Box) -> NotificationCenter.ObservationToken in
            c.addObserver(of: s, for: NotificationCenter.BaseMessageIdentifier<Am>(), using: { @Sendable (m: Am) async -> Void in _ = m })
        }
        r.record("compiled", true)
    }
}
