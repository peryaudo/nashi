// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_dimensions_1_negative1(_ r: Recorder) {
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
        let t = input[0]
        output[0] = 0.15 + 0.7 * t
        output[1] = 0.35 + 0.3 * t
        output[2] = 0.8 - 0.6 * t
        output[3] = 1
    }, releaseInfo: nil)
    let candidate = CGFunction(info: nil, domainDimension: 1, domain: nil, rangeDimension: -1, range: nil, callbacks: &callbacks)
    r.record("created", candidate != nil)
}
