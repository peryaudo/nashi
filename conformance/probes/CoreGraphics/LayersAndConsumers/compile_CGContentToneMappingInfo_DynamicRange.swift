// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGContentToneMappingInfo_DynamicRange(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGContentToneMappingInfo.DynamicRange.self)
        let _: CGContentToneMappingInfo.DynamicRange = CGContentToneMappingInfo.DynamicRange.standard
        let _: CGContentToneMappingInfo.DynamicRange = CGContentToneMappingInfo.DynamicRange.constrained
        let _: CGContentToneMappingInfo.DynamicRange = CGContentToneMappingInfo.DynamicRange.high
    }
    r.record("compiles", true)
}
