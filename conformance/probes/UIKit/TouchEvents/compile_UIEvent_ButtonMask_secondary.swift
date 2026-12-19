// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_ButtonMask_secondary(_ r: Recorder) {
    let _: () -> UIEvent.ButtonMask = { UIEvent.ButtonMask.secondary }
    r.record("compiled", true)
}
