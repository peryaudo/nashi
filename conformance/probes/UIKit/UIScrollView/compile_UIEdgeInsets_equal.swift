// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_equal(_ r: Recorder) {
    let _: (UIEdgeInsets, UIEdgeInsets) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
