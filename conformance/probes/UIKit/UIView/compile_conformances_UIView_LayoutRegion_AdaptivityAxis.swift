// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_conformances_UIView_LayoutRegion_AdaptivityAxis(_ r: Recorder) {
    func require0<T: Equatable>(_ type: T.Type) {}
    require0(UIView.LayoutRegion.AdaptivityAxis.self)
    func require1<T: Hashable>(_ type: T.Type) {}
    require1(UIView.LayoutRegion.AdaptivityAxis.self)
    r.record("compiled", true)
}
