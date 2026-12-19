// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_reflected_CGDataProviderDirectCallbacks(_ r: Recorder) {
    r.record("name", String(reflecting: CGDataProviderDirectCallbacks.self))
}
