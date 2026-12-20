// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNShowPreviewsSetting_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UNShowPreviewsSetting? = { UNShowPreviewsSetting(rawValue: $0) }
    r.record("compiles", true)
}
