// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIReturnKeyType_search(_ r: Recorder) {
    let _: () -> UIReturnKeyType = { .search }
    r.record("compiled", true)
}
