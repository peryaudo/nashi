// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_type_UIApplication_State(_ r: Recorder) {
    let _: UIApplication.State.Type = UIApplication.State.self
    r.record("compiled", true)
}
