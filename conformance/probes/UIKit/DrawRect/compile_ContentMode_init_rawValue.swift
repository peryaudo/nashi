// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_ContentMode_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIView.ContentMode? = UIView.ContentMode.init(rawValue:)
    r.record("compiled", true)
}
