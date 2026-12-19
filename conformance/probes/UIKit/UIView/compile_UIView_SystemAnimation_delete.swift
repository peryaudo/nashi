// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_SystemAnimation_delete(_ r: Recorder) {
    let _: UIView.SystemAnimation = UIView.SystemAnimation.delete
    r.record("compiled", true)
}
