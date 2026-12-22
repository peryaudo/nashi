// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_ObservationToken_conformances(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func require<T: Equatable & Hashable & Sendable & SendableMetatype>(_: T.Type) {}
        require(NotificationCenter.ObservationToken.self)
        r.record("compiled", true)
    }
}
