// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_OpenExternalURLOptionsKey_eventAttribution(_ r: Recorder) {
    let reference = { () -> UIApplication.OpenExternalURLOptionsKey in UIApplication.OpenExternalURLOptionsKey.eventAttribution }
    _ = reference
    r.record("compiles", true)
}
