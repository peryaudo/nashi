// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIApplication_openSettingsURLString() -> String {
    UIApplication.openSettingsURLString
}

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_openSettingsURLString(_ r: Recorder) {
    _ = reference_compile_UIApplication_openSettingsURLString
    r.record("compiles", true)
}
