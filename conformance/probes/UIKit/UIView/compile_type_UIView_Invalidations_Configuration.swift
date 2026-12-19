// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIView_Invalidations_Configuration(_ r: Recorder) {
    let _: UIView.Invalidations.Configuration.Type = UIView.Invalidations.Configuration.self
    r.record("compiled", true)
}
