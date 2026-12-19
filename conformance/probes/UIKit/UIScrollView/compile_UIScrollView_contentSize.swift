// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_contentSize(_ r: Recorder) {
    let _: (UIScrollView) -> CGSize = { $0.contentSize }
    let _: (UIScrollView, CGSize) -> Void = { $0.contentSize = $1 }
    r.record("compiled", true)
}
