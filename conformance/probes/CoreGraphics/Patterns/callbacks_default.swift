// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_callbacks_default(_ r: Recorder) {
    let value = CGPatternCallbacks()
    r.record("version", value.version)
    r.record("drawNil", value.drawPattern == nil)
    r.record("releaseNil", value.releaseInfo == nil)
}
