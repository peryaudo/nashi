// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_opaqueSeparator(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.opaqueSeparator }
    r.record("compiled", true)
}
