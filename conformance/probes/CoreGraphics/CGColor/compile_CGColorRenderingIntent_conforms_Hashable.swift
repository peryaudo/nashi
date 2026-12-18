// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent:Hashable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorRenderingIntent_conforms_Hashable<T: Hashable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_conforms_Hashable(_ r: Recorder) {
    requires_compile_CGColorRenderingIntent_conforms_Hashable(CGColorRenderingIntent.self)
    r.record("compiled", true)
}
