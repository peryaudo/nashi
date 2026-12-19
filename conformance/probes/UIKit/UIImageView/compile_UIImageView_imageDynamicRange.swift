// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_imageDynamicRange(_ r: Recorder) {
    let _: (UIImageView) -> UIImage.DynamicRange = { $0.imageDynamicRange }
    r.record("compiled", true)
}
