// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIView_Invalidations_Layout(_ r: Recorder) {
    let _: UIView.Invalidations.Layout.Type = UIView.Invalidations.Layout.self
    r.record("compiled", true)
}
