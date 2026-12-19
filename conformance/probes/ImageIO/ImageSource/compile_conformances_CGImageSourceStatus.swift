// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus:BitwiseCopyable.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_conformances_CGImageSourceStatus(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) {}
    need(CGImageSourceStatus.self)
    r.record("compiled", true)
}
