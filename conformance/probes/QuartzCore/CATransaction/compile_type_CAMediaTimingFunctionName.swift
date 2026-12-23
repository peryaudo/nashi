// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransaction_compile_type_CAMediaTimingFunctionName(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAMediaTimingFunctionName.self)
    let _: (String) -> CAMediaTimingFunctionName = { CAMediaTimingFunctionName(rawValue: $0) }
    let _: [CAMediaTimingFunctionName] = [.linear, .easeIn, .easeOut, .easeInEaseOut, .default]
    let _: (CAMediaTimingFunctionName) -> String = { $0.rawValue }
    r.record("compiled", true)
}
