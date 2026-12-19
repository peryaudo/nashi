// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImageComponentInfo_conforms_CaseIterable(_ r: Recorder) {
    func need<T: CaseIterable>(_: T.Type) {}
    need(CGImageComponentInfo.self)
    r.record("compiles", true)
}
