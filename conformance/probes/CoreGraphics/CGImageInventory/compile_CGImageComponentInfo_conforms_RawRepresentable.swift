// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImageComponentInfo_conforms_RawRepresentable(_ r: Recorder) {
    func need<T: RawRepresentable>(_: T.Type) {}
    need(CGImageComponentInfo.self)
    r.record("compiles", true)
}
