// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_withScrollIndicatorsShown_forContentOffsetChanges(_ r: Recorder) {
    let _: (UIScrollView, () -> Void) -> Void = { $0.withScrollIndicatorsShown(forContentOffsetChanges: $1) }
    r.record("compiled", true)
}
