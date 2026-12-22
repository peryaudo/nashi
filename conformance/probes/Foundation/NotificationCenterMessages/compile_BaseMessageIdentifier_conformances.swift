// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_BaseMessageIdentifier_conformances(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func require<T: NotificationCenter.MessageIdentifier & Sendable & SendableMetatype>(_: T.Type) {}
        require(NotificationCenter.BaseMessageIdentifier<Int>.self)
        r.record("compiled", true)
    }
}
