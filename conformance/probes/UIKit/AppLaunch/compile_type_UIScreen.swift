// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_type_UIScreen(_ r: Recorder) {
    let _: NSObject.Type = UIScreen.self
    r.record("compiled", true)
}
