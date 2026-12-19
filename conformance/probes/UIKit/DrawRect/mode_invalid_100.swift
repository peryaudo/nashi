// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_mode_invalid_100(_ r: Recorder) {
    r.record("value", UIView.ContentMode(rawValue: 100)?.rawValue)
}
