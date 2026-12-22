// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_AsyncMessage_name(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func name<T: NotificationCenter.AsyncMessage>(_: T.Type) -> Notification.Name { T.name }
        let _: (Am.Type) -> Notification.Name = { name($0) }
        r.record("compiled", true)
    }
}
