// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_resizableSnapshotView_from_afterScreenUpdates_withCapInsets(_ r: Recorder) {
    let _: (UIView, CGRect, Bool, UIEdgeInsets) -> UIView? = { $0.resizableSnapshotView(from: $1, afterScreenUpdates: $2, withCapInsets: $3) }
    r.record("compiled", true)
}
