// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_named_in_variableValue_configuration(_ r: Recorder) {
    let _: (String, Bundle?, Double, UIImage.Configuration?) -> UIImage? = { UIImage(named: $0, in: $1, variableValue: $2, configuration: $3) }
    r.record("compiles", true)
}
