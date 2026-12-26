// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics

// docs/spec/UIKit/UIImage.md, "Image assets and identification".

// https://developer.apple.com/documentation/uikit/uiaccessibilityidentification
@objc public protocol UIAccessibilityIdentification: NSObjectProtocol {
    @MainActor var accessibilityIdentifier: String? { get set }
}

// https://developer.apple.com/documentation/uikit/uiitemproviderpresentationsizeproviding
@MainActor @objc public protocol UIItemProviderPresentationSizeProviding: NSObjectProtocol {
    var preferredPresentationSizeForItemProvider: CGSize { get }
}

extension UIImage: UIAccessibilityIdentification, UIItemProviderPresentationSizeProviding {}

extension UIView: UIAccessibilityIdentification {}
