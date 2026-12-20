// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_CGRect_inset_by(_ r: Recorder) {
    let _: (CGRect, UIEdgeInsets) -> CGRect = { $0.inset(by: $1) }
    r.record("compiled", true)
}
