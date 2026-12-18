// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_conforms_CGBitmapInfo_CustomReflectable(_ r: Recorder) {
    func need<T: CustomReflectable>(_: T.Type) {}
    need(CGBitmapInfo.self)
    r.record("compiles", true)
}
