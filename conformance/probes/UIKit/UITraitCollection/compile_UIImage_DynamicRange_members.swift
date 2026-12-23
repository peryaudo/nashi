// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UIImage_DynamicRange_members(_ r: Recorder) {
    let _: UIImage.DynamicRange = .unspecified
    let _: UIImage.DynamicRange = .standard
    let _: UIImage.DynamicRange = .constrainedHigh
    let _: UIImage.DynamicRange = .high
    let _: (Int) -> UIImage.DynamicRange? = { UIImage.DynamicRange(rawValue: $0) }
    let _: (UIImage.DynamicRange) -> Int = { $0.rawValue }
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UIImage.DynamicRange.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UIImage.DynamicRange.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UIImage.DynamicRange.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UIImage.DynamicRange.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UIImage.DynamicRange.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UIImage.DynamicRange.self)
    r.record("compiled", true)
}
