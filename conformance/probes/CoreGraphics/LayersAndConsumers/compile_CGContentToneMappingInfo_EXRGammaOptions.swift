// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGContentToneMappingInfo_EXRGammaOptions(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGContentToneMappingInfo.EXRGammaOptions.self)

        let _: () -> CGContentToneMappingInfo.EXRGammaOptions = CGContentToneMappingInfo.EXRGammaOptions.init
        let _: (Float, Float, Float, Float) -> CGContentToneMappingInfo.EXRGammaOptions = CGContentToneMappingInfo.EXRGammaOptions.init(defog:exposure:kneeHigh:kneeLow:)
        let _: WritableKeyPath<CGContentToneMappingInfo.EXRGammaOptions, Float> = \CGContentToneMappingInfo.EXRGammaOptions.defog
        let _: WritableKeyPath<CGContentToneMappingInfo.EXRGammaOptions, Float> = \CGContentToneMappingInfo.EXRGammaOptions.exposure
        let _: WritableKeyPath<CGContentToneMappingInfo.EXRGammaOptions, Float> = \CGContentToneMappingInfo.EXRGammaOptions.kneeHigh
        let _: WritableKeyPath<CGContentToneMappingInfo.EXRGammaOptions, Float> = \CGContentToneMappingInfo.EXRGammaOptions.kneeLow
    }
    r.record("compiles", true)
}
