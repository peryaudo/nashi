// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_layerClass(_ r: Recorder) {
    let _: AnyClass = UIView.layerClass
    r.record("compiled", true)
}
