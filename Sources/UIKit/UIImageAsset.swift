// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

// docs/spec/UIKit/UIImage.md, "Image assets and identification".
// https://developer.apple.com/documentation/uikit/uiimageasset
// Only registrations by appearance are recorded: other traits, configurations and coding trap.
@objc(UIImageAsset)
open class UIImageAsset: NSObject, NSSecureCoding, @unchecked Sendable {
    private let lock = NSLock()
    private var registered: [UIUserInterfaceStyle: UIImage] = [:]
    /// Whether this is the asset an image has unasked, whose contents are not recorded.
    private let ownedByImage: Bool

    public override init() {
        ownedByImage = false
        super.init()
    }
    init(ownedByImage: Void) {
        self.ownedByImage = true
        super.init()
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIImageAsset.init(coder:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIImageAsset.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIImageAsset.encode(with:)") }

    open func register(_ image: UIImage, with traitCollection: UITraitCollection) {
        let style = appearance(of: traitCollection, "UIImageAsset.register(_:with:)")
        let stored = image.assetCopy()
        lock.withLock { registered[style] = stored }
        image.register(in: self)
    }
    open func register(_ image: UIImage, with configuration: UIImage.Configuration) { nashiUnimplemented("UIImageAsset.register(_:with:) of a configuration") }
    open func unregister(imageWith traitCollection: UITraitCollection) {
        let style = appearance(of: traitCollection, "UIImageAsset.unregister(imageWith:)")
        lock.withLock { registered[style] = nil }
    }
    open func unregisterImage(with configuration: UIImage.Configuration) { nashiUnimplemented("UIImageAsset.unregisterImage(with:)") }

    // The oracle answers no object for some traits, where the documented type is `UIImage`; only an
    // implicitly unwrapped one lets a caller see that.
    open func image(with traitCollection: UITraitCollection) -> UIImage! {
        guard !ownedByImage else { nashiUnimplemented("UIImageAsset.image(with:) of an image's own asset") }
        let asked = traitCollection.userInterfaceStyle
        guard asked != .unspecified || DeviceAppearance.style == .light else {
            nashiUnimplemented("UIImageAsset.image(with:) of unspecified traits in dark appearance")
        }
        let style = asked == .unspecified ? .light : asked
        let (found, empty) = lock.withLock { (registered[style], registered.isEmpty) }
        if let found { return found.assetCopy(of: self) }
        guard empty || style == .dark else {
            nashiUnimplemented("UIImageAsset.image(with:) of light traits where only dark is registered")
        }
        return nil
    }
    open func image(with configuration: UIImage.Configuration) -> UIImage { nashiUnimplemented("UIImageAsset.image(with:) of a configuration") }

    /// The image for an appearance where both are registered; nil where appearance changes nothing.
    func variant(dark: Bool) -> UIImage? {
        lock.withLock { registered.count == 2 ? registered[dark ? .dark : .light] : nil }
    }

    private func appearance(of traits: UITraitCollection, _ member: String) -> UIUserInterfaceStyle {
        var only = TraitValues()
        only.userInterfaceStyle = traits.userInterfaceStyle
        guard !ownedByImage, only.userInterfaceStyle != .unspecified, traits.values == only else {
            nashiUnimplemented(member)
        }
        return only.userInterfaceStyle
    }
}
