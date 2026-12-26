// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

// docs/spec/UIKit/UIImage.md, "Image assets and identification".
// https://developer.apple.com/documentation/uikit/uiimageasset
// No asset holds an image: what registers, retrieves or codes one traps.
@objc(UIImageAsset)
open class UIImageAsset: NSObject, NSSecureCoding, @unchecked Sendable {
    public override init() { super.init() }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIImageAsset.init(coder:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIImageAsset.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIImageAsset.encode(with:)") }
    open func register(_ image: UIImage, with traitCollection: UITraitCollection) { nashiUnimplemented("UIImageAsset.register(_:with:)") }
    open func register(_ image: UIImage, with configuration: UIImage.Configuration) { nashiUnimplemented("UIImageAsset.register(_:with:)") }
    open func unregister(imageWith traitCollection: UITraitCollection) { nashiUnimplemented("UIImageAsset.unregister(imageWith:)") }
    open func unregisterImage(with configuration: UIImage.Configuration) { nashiUnimplemented("UIImageAsset.unregisterImage(with:)") }
    open func image(with traitCollection: UITraitCollection) -> UIImage { nashiUnimplemented("UIImageAsset.image(with:)") }
    open func image(with configuration: UIImage.Configuration) -> UIImage { nashiUnimplemented("UIImageAsset.image(with:)") }
}
