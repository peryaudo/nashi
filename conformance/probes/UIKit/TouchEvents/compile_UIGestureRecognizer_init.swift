// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_init(_ r: Recorder) {
    let _: () -> UIGestureRecognizer = { UIGestureRecognizer() }
    r.record("compiled", true)
}
