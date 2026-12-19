// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_nil_evaluator(_ r: Recorder) {
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: nil, releaseInfo: nil)
    let function = CGFunction(info: nil, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: nil, callbacks: &callbacks)
    r.record("created", function != nil)
}
