// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_conforms_Equatable(_ r: Recorder) {
    func need<T: Equatable>(_: T.Type) {}
    need(CGDataProvider.self)
    r.record("compiles", true)
}
