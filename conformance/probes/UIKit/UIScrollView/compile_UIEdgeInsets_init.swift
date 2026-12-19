// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_init(_ r: Recorder) {
    let _: () -> UIEdgeInsets = { UIEdgeInsets() }
    r.record("compiled", true)
}
