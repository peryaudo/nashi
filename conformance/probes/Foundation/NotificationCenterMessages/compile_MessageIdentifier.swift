// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

@available(iOS 26.0, *)
private struct Id: NotificationCenter.MessageIdentifier {
    typealias MessageType = Int
}

func probe_Foundation_NotificationCenterMessages_compile_MessageIdentifier(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func require<T: NotificationCenter.MessageIdentifier>(_: T.Type) {}
        require(Id.self)
        r.record("compiled", true)
    }
}
