// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UIApplication_windows(_ r: Recorder) {
    let reference = { () -> [UIKit.UIWindow] in UIKit.UIApplication.shared.windows }
    _ = reference
    r.record("compiles", true)
}
