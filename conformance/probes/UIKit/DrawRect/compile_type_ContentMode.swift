// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_type_ContentMode(_ r: Recorder) {
    let _: UIView.ContentMode.Type = UIView.ContentMode.self
    r.record("compiled", true)
}
