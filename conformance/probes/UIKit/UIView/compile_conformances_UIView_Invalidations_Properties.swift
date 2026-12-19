// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_conformances_UIView_Invalidations_Properties(_ r: Recorder) {
    func require0<T: UIViewInvalidating>(_ type: T.Type) {}
    require0(UIView.Invalidations.Properties.self)
    r.record("compiled", true)
}
