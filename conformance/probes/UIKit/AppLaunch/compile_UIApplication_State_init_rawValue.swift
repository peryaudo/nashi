// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_State_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIApplication.State? = { UIApplication.State(rawValue: $0) }
    r.record("compiled", true)
}
