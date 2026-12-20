// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import DeveloperToolsSupport
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_resource(_ r: Recorder) {
    let _: (ImageResource) -> UIImage = { UIImage(resource: $0) }
    r.record("compiles", true)
}
