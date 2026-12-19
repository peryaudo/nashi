// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_LaunchOptionsKey_init_rawValue(_ r: Recorder) {
    let _: (String) -> UIApplication.LaunchOptionsKey = { UIApplication.LaunchOptionsKey(rawValue: $0) }
    r.record("compiled", true)
}
