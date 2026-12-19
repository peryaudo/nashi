// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_preferredImageDynamicRange(_ r: Recorder) {
    let _: (UIImageView) -> UIImage.DynamicRange = { $0.preferredImageDynamicRange }
    let _: (UIImageView, UIImage.DynamicRange) -> Void = { $0.preferredImageDynamicRange = $1 }
    r.record("compiled", true)
}
