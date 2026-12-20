// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_byPreparingThumbnail_ofSize(_ r: Recorder) {
    let _: (UIImage, CGSize) async -> UIImage? = { await $0.byPreparingThumbnail(ofSize: $1) }
    r.record("compiles", true)
}
