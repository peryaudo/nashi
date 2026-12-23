// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGContentToneMappingInfo_Identifiable(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func identifiable<T: Identifiable>(_: T.Type) {}
        identifiable(CGContentToneMappingInfo.self)
    }
    r.record("compiles", true)
}
