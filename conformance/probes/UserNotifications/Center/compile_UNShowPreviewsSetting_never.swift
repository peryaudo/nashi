// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNShowPreviewsSetting_never(_ r: Recorder) {
    let _: UNShowPreviewsSetting = .never
    let _: (UNShowPreviewsSetting) -> Bool = { value in
        if case .never = value { return true }
        return false
    }
    r.record("compiles", true)
}
