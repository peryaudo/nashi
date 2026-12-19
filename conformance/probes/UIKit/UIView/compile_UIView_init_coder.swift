// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UIView? = { UIView(coder: $0) }
    r.record("compiled", true)
}
