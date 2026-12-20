// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UILabel_init_frame(_ r: Recorder) {
    let _: (CGRect) -> UILabel = { UILabel(frame: $0) }
    r.record("compiled", true)
}
