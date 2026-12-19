// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_IndexDisplayMode_automatic(_ r: Recorder) {
    let _: UIScrollView.IndexDisplayMode = UIScrollView.IndexDisplayMode.automatic
    r.record("compiled", true)
}
