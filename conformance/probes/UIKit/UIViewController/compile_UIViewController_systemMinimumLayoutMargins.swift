// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_systemMinimumLayoutMargins(_ r: Recorder) {
    let _: (UIViewController) -> NSDirectionalEdgeInsets = { $0.systemMinimumLayoutMargins }
    r.record("compiled", true)
}
