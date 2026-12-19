// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_Phase_regionEntered(_ r: Recorder) {
    let _: () -> UITouch.Phase = { UITouch.Phase.regionEntered }
    r.record("compiled", true)
}
