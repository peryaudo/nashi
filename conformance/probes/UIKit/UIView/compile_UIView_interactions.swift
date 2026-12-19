// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_interactions(_ r: Recorder) {
    let _: (UIView) -> [any UIInteraction] = { $0.interactions }
    let _: (UIView, [any UIInteraction]) -> Void = { $0.interactions = $1 }
    r.record("compiled", true)
}
