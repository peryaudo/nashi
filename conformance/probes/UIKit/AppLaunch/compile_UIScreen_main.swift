// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIScreen_main(_ r: Recorder) {
    let _: () -> UIScreen = { UIScreen.main }
    r.record("compiled", true)
}
