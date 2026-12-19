// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_Invalidations_Properties_init(_ r: Recorder) {
    let _: () -> UIView.Invalidations.Properties = { UIView.Invalidations.Properties() }
    r.record("compiled", true)
}
