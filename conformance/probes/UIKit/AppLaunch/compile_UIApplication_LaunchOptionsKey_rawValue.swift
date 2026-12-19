// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_LaunchOptionsKey_rawValue(_ r: Recorder) {
    let _: (UIApplication.LaunchOptionsKey) -> String = { $0.rawValue }
    r.record("compiled", true)
}
