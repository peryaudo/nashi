// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_reflect_CGColorRenderingIntent(_ r: Recorder) {
    r.record("name", String(reflecting: CGColorRenderingIntent.self))
}
