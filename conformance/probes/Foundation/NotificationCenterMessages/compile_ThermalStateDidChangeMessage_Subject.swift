// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_ThermalStateDidChangeMessage_Subject(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: ProcessInfo.Type = ProcessInfo.ThermalStateDidChangeMessage.Subject.self
        r.record("compiled", true)
    }
}
