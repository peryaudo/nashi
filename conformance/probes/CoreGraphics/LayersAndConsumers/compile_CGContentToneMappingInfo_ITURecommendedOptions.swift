// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGContentToneMappingInfo_ITURecommendedOptions(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGContentToneMappingInfo.ITURecommendedOptions.self)

        let _: () -> CGContentToneMappingInfo.ITURecommendedOptions = CGContentToneMappingInfo.ITURecommendedOptions.init
        let _: (Bool, Bool, Bool, Bool) -> CGContentToneMappingInfo.ITURecommendedOptions = CGContentToneMappingInfo.ITURecommendedOptions.init(skipBoostToHDR:use100nitsHLGOOTF:useBT1886ForCoreVideoGamma:useLegacyHDREcosystem:)
        let _: WritableKeyPath<CGContentToneMappingInfo.ITURecommendedOptions, Bool> = \CGContentToneMappingInfo.ITURecommendedOptions.skipBoostToHDR
        let _: WritableKeyPath<CGContentToneMappingInfo.ITURecommendedOptions, Bool> = \CGContentToneMappingInfo.ITURecommendedOptions.use100nitsHLGOOTF
        let _: WritableKeyPath<CGContentToneMappingInfo.ITURecommendedOptions, Bool> = \CGContentToneMappingInfo.ITURecommendedOptions.useBT1886ForCoreVideoGamma
        let _: WritableKeyPath<CGContentToneMappingInfo.ITURecommendedOptions, Bool> = \CGContentToneMappingInfo.ITURecommendedOptions.useLegacyHDREcosystem
    }
    r.record("compiles", true)
}
