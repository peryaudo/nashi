// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UILabel_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UILabel? = { UILabel(coder: $0) }
    r.record("compiled", true)
}
