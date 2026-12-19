// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIScreen_nativeScale(_ r: Recorder) {
    let _: (UIScreen) -> CGFloat = { $0.nativeScale }
    r.record("compiled", true)
}
