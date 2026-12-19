// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_ContentMode_rawValue(_ r: Recorder) {
    let _: (UIView.ContentMode) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
