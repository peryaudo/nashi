// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_LayoutRegion_readableContent_cornerAdaptation(_ r: Recorder) {
    let _: (UIView.LayoutRegion.AdaptivityAxis?) -> UIView.LayoutRegion = { UIView.LayoutRegion.readableContent(cornerAdaptation: $0) }
    r.record("compiled", true)
}
