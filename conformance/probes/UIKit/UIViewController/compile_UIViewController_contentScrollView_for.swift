// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_contentScrollView_for(_ r: Recorder) {
    let _: (UIViewController, NSDirectionalRectEdge) -> UIScrollView? = { $0.contentScrollView(for: $1) }
    r.record("compiled", true)
}
