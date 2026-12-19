// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_indexDisplayMode(_ r: Recorder) {
    let _: (UIScrollView) -> UIScrollView.IndexDisplayMode = { $0.indexDisplayMode }
    let _: (UIScrollView, UIScrollView.IndexDisplayMode) -> Void = { $0.indexDisplayMode = $1 }
    r.record("compiled", true)
}
