// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_addObserver_async_messageType(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { (c: NotificationCenter, s: Box?) -> [NotificationCenter.ObservationToken] in
            [c.addObserver(of: s, for: Am.self, using: { @Sendable (m: Am) async -> Void in _ = m }),
             c.addObserver(for: Am.self, using: { @Sendable (m: Am) async -> Void in _ = m })]
        }
        r.record("compiled", true)
    }
}
