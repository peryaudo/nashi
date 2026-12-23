// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGContentToneMappingInfo_LightLevel(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGContentToneMappingInfo.LightLevel.self)

        let _: (Float) -> CGContentToneMappingInfo.LightLevel = CGContentToneMappingInfo.LightLevel.relative
        let _: (Int) -> CGContentToneMappingInfo.LightLevel = CGContentToneMappingInfo.LightLevel.nits
    }
    r.record("compiles", true)
}
