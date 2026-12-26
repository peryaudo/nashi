// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_imageAsset(_ r: Recorder) {
    let _: (UIImage) -> UIImageAsset? = { $0.imageAsset }
    // UIImageAsset's members and conformances are only referenced, never called.
    let _: () -> UIImageAsset = { UIImageAsset() }
    let _: (NSCoder) -> UIImageAsset? = { UIImageAsset(coder: $0) }
    let _: () -> Bool = { UIImageAsset.supportsSecureCoding }
    let _: (UIImageAsset, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: (UIImageAsset, UIImage, UITraitCollection) -> Void = { $0.register($1, with: $2) }
    let _: (UIImageAsset, UIImage, UIImage.Configuration) -> Void = { $0.register($1, with: $2) }
    let _: (UIImageAsset, UITraitCollection) -> Void = { $0.unregister(imageWith: $1) }
    let _: (UIImageAsset, UIImage.Configuration) -> Void = { $0.unregisterImage(with: $1) }
    let _: (UIImageAsset, UITraitCollection) -> UIImage = { $0.image(with: $1) }
    let _: (UIImageAsset, UIImage.Configuration) -> UIImage = { $0.image(with: $1) }
    func need<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable
        & Hashable & NSCoding & NSObjectProtocol & NSSecureCoding & Sendable & SendableMetatype>(_: T.Type) {}
    need(UIImageAsset.self)
    r.record("compiles", true)
}
