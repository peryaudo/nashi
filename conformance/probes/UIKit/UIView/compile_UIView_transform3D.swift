// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_transform3D(_ r: Recorder) {
    let _: (UIView) -> CATransform3D = { $0.transform3D }
    let _: (UIView, CATransform3D) -> Void = { $0.transform3D = $1 }
    r.record("compiled", true)
}
