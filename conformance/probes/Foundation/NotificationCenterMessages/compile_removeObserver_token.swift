// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_removeObserver_token(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { (c: NotificationCenter, t: NotificationCenter.ObservationToken) in c.removeObserver(t) }
        r.record("compiled", true)
    }
}
