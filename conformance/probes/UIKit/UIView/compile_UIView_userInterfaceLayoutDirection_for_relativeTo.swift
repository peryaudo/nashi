// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_userInterfaceLayoutDirection_for_relativeTo(_ r: Recorder) {
    let _: (UISemanticContentAttribute, UIUserInterfaceLayoutDirection) -> UIUserInterfaceLayoutDirection = { UIView.userInterfaceLayoutDirection(for: $0, relativeTo: $1) }
    r.record("compiled", true)
}
