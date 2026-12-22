// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
}

func probe_Foundation_NotificationCenterMessages_compile_messages_subject_identifier(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func require<S: Sendable & AsyncSequence>(_: S) where S.Element == Am, S.Failure == Never {}
        let _ = { (c: NotificationCenter, s: Box) in
            require(c.messages(of: s, for: NotificationCenter.BaseMessageIdentifier<Am>()))
            require(c.messages(of: s, for: NotificationCenter.BaseMessageIdentifier<Am>(), bufferSize: 2))
        }
        r.record("compiled", true)
    }
}
