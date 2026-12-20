// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIBackgroundFetchResult_rawValue(_ r: Recorder) {
    let reference = { (value: UIBackgroundFetchResult) -> UInt in value.rawValue }
    _ = reference
    r.record("compiles", true)
}
