// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent:BitwiseCopyable.
import CoreGraphics
import Foundation
import ProbeKit

private func requires_compile_CGColorRenderingIntent_conforms_BitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_conforms_BitwiseCopyable(_ r: Recorder) {
    requires_compile_CGColorRenderingIntent_conforms_BitwiseCopyable(CGColorRenderingIntent.self)
    r.record("compiled", true)
}
