// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_layoutFittingCompressedSize(_ r: Recorder) {
    let _: CGSize = UIView.layoutFittingCompressedSize
    r.record("compiled", true)
}
