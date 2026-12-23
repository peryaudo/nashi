// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGContentToneMappingInfo(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGContentToneMappingInfo.self)

        let _: (CGContentToneMappingInfo, CGContentToneMappingInfo) -> Bool = (==)
        let _: (CGContentToneMappingInfo.DefaultOptions) -> CGContentToneMappingInfo = CGContentToneMappingInfo.`default`
        let _: (CGContentToneMappingInfo.DefaultOptions) -> CGContentToneMappingInfo = CGContentToneMappingInfo.imageSpecificLumaScaling
        let _: (CGContentToneMappingInfo.DefaultOptions) -> CGContentToneMappingInfo = CGContentToneMappingInfo.referenceWhiteBased
        let _: (CGContentToneMappingInfo.ITURecommendedOptions) -> CGContentToneMappingInfo = CGContentToneMappingInfo.ituRecommended
        let _: (CGContentToneMappingInfo.EXRGammaOptions) -> CGContentToneMappingInfo = CGContentToneMappingInfo.exrGamma
        let _: CGContentToneMappingInfo = CGContentToneMappingInfo.none
    }
    r.record("compiles", true)
}
