// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_filters(_ r: Recorder) {
    let _: (CALayer) -> [Any]? = { $0.filters }
    let _: (CALayer, [Any]?) -> Void = { $0.filters = $1 }
    r.record("compiled", true)
}
