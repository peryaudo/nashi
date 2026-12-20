// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBarStyle_blackTranslucent(_ r: Recorder) {
    let _: () -> UIBarStyle = { UIBarStyle.blackTranslucent }
    r.record("compiled", true)
}
