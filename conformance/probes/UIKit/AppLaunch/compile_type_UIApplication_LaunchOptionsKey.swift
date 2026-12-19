// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_type_UIApplication_LaunchOptionsKey(_ r: Recorder) {
    let _: UIApplication.LaunchOptionsKey.Type = UIApplication.LaunchOptionsKey.self
    r.record("compiled", true)
}
