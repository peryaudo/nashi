// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_systemName_variableValue_configuration(_ r: Recorder) {
    let _: (String, Double, UIImage.Configuration?) -> UIImage? = { UIImage(systemName: $0, variableValue: $1, configuration: $2) }
    r.record("compiles", true)
}
