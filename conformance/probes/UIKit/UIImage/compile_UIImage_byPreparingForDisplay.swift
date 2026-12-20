// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_byPreparingForDisplay(_ r: Recorder) {
    let _: (UIImage) async -> UIImage? = { await $0.byPreparingForDisplay() }
    r.record("compiles", true)
}
