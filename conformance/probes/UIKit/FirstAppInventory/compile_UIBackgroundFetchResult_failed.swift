// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIBackgroundFetchResult_failed(_ r: Recorder) {
    let _: UIBackgroundFetchResult = UIBackgroundFetchResult.failed
    r.record("compiles", true)
}
