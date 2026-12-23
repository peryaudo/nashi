// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGContentToneMappingInfo_DefaultOptions(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGContentToneMappingInfo.DefaultOptions.self)

        let _: () -> CGContentToneMappingInfo.DefaultOptions = CGContentToneMappingInfo.DefaultOptions.init
        let _: (CGContentToneMappingInfo.LightLevel, CGContentToneMappingInfo.DynamicRange) -> CGContentToneMappingInfo.DefaultOptions = CGContentToneMappingInfo.DefaultOptions.init(contentAverageLightLevel:preferredDynamicRange:)
        let _: WritableKeyPath<CGContentToneMappingInfo.DefaultOptions, CGContentToneMappingInfo.LightLevel> = \CGContentToneMappingInfo.DefaultOptions.contentAverageLightLevel
        let _: WritableKeyPath<CGContentToneMappingInfo.DefaultOptions, CGContentToneMappingInfo.DynamicRange> = \CGContentToneMappingInfo.DefaultOptions.preferredDynamicRange
    }
    r.record("compiles", true)
}
