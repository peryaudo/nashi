// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent:Sendable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorRenderingIntent_conforms_Sendable<T: Sendable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_conforms_Sendable(_ r: Recorder) {
    requires_compile_CGColorRenderingIntent_conforms_Sendable(CGColorRenderingIntent.self)
    r.record("compiled", true)
}
