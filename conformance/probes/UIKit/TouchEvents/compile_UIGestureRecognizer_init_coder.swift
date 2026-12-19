// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UIGestureRecognizer? = { arg0 in UIGestureRecognizer(coder: arg0) }
    r.record("compiled", true)
}
