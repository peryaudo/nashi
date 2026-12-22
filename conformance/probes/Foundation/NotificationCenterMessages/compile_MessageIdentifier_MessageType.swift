// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_MessageIdentifier_MessageType(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func type<T: NotificationCenter.MessageIdentifier>(_: T.Type) -> T.MessageType.Type { T.MessageType.self }
        let _: Int.Type = type(NotificationCenter.BaseMessageIdentifier<Int>.self)
        r.record("compiled", true)
    }
}
