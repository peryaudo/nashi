// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_type_UIScrollView_IndexDisplayMode(_ r: Recorder) {
    let _: UIScrollView.IndexDisplayMode.Type = UIScrollView.IndexDisplayMode.self
    r.record("compiled", true)
}
