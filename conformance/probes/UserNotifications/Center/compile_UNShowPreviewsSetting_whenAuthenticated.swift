// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNShowPreviewsSetting_whenAuthenticated(_ r: Recorder) {
    let _: UNShowPreviewsSetting = .whenAuthenticated
    let _: (UNShowPreviewsSetting) -> Bool = { value in
        if case .whenAuthenticated = value { return true }
        return false
    }
    r.record("compiles", true)
}
