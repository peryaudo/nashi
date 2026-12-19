// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_callbacks_defaults(_ r: Recorder) {
    let callbacks = CGFunctionCallbacks()
    r.record("version", callbacks.version)
    r.record("evaluateNil", callbacks.evaluate == nil)
    r.record("releaseNil", callbacks.releaseInfo == nil)
}
