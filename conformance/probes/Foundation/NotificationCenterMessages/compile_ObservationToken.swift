// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_ObservationToken(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: NotificationCenter.ObservationToken.Type = NotificationCenter.ObservationToken.self
        r.record("compiled", true)
    }
}
