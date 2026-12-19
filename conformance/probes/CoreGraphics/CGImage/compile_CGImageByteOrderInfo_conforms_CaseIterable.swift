// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageByteOrderInfo_conforms_CaseIterable(_ r: Recorder) {
    func need<T: CaseIterable>(_: T.Type) {}
    need(CGImageByteOrderInfo.self)
    r.record("compiles", true)
}
