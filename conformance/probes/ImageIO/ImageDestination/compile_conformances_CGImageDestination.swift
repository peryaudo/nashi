// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_conformances_CGImageDestination(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CGImageDestination.self)
    r.record("compiled", true)
}
