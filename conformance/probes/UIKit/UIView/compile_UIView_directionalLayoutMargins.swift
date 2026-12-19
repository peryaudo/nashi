// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_directionalLayoutMargins(_ r: Recorder) {
    let _: (UIView) -> NSDirectionalEdgeInsets = { $0.directionalLayoutMargins }
    let _: (UIView, NSDirectionalEdgeInsets) -> Void = { $0.directionalLayoutMargins = $1 }
    r.record("compiled", true)
}
