// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_Phase_cancelled(_ r: Recorder) {
    let _: () -> UITouch.Phase = { UITouch.Phase.cancelled }
    r.record("compiled", true)
}
