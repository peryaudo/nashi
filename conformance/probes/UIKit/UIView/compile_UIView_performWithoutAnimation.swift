// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_performWithoutAnimation(_ r: Recorder) {
    let _: (() -> Void) -> Void = { UIView.performWithoutAnimation($0) }
    r.record("compiled", true)
}
