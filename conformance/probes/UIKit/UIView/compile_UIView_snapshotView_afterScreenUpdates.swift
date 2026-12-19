// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_snapshotView_afterScreenUpdates(_ r: Recorder) {
    let _: (UIView, Bool) -> UIView? = { $0.snapshotView(afterScreenUpdates: $1) }
    r.record("compiled", true)
}
