// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_init_frame(_ r: Recorder) {
    let _: (CGRect) -> UINavigationBar = { UINavigationBar(frame: $0) }
    r.record("compiled", true)
}
