// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_post_async_subject(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { (c: NotificationCenter, s: Box) in c.post(Am(), subject: s) }
        r.record("compiled", true)
    }
}
