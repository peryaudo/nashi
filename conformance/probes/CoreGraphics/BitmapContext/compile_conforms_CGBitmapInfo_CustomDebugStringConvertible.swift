// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_conforms_CGBitmapInfo_CustomDebugStringConvertible(_ r: Recorder) {
    func need<T: CustomDebugStringConvertible>(_: T.Type) {}
    need(CGBitmapInfo.self)
    r.record("compiles", true)
}
