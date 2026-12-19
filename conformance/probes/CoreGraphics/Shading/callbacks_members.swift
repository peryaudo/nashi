// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_callbacks_members(_ r: Recorder) {
    var callbacks = CGFunctionCallbacks(version: 7, evaluate: { _, input, output in output[0] = input[0] * 2 }, releaseInfo: nil)
    r.record("version", callbacks.version)
    r.record("releaseNil", callbacks.releaseInfo == nil)
    var input: CGFloat = 0.25
    var output: CGFloat = 0
    callbacks.evaluate?(nil, &input, &output)
    r.record("result", Double(output))
    callbacks.version = 3
    callbacks.evaluate = nil
    callbacks.releaseInfo = { _ in }
    r.record("assignedVersion", callbacks.version)
    r.record("assignedEvaluateNil", callbacks.evaluate == nil)
    r.record("assignedReleaseNil", callbacks.releaseInfo == nil)
}
