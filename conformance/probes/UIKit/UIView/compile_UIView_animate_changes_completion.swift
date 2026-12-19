// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import SwiftUI
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_animate_changes_completion(_ r: Recorder) {
    let _: (Animation, () -> Void, (() -> Void)?) -> Void = { UIView.animate($0, changes: $1, completion: $2) }
    r.record("compiled", true)
}
