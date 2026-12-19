// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFArray:Equatable.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_conformances_CFArray(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CFArray.self)
    r.record("compiled", true)
}
