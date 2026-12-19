// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIScreen_nativeBounds(_ r: Recorder) {
    let _: (UIScreen) -> CGRect = { $0.nativeBounds }
    r.record("compiled", true)
}
