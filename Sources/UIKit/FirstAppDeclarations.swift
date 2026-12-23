// SPDX-License-Identifier: Apache-2.0

// Declaration-only surface from docs/spec/UIKit/FirstAppInventory.md and
// UIImage.md. Runtime behavior belongs to those areas.
import Foundation
import CoreGraphics
internal import NashiRuntime

@frozen public enum UIBackgroundFetchResult: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case newData, noData, failed

    public init?(rawValue: UInt) { nashiUnimplemented("UIBackgroundFetchResult.init(rawValue:)") }
    public var rawValue: UInt { nashiUnimplemented("UIBackgroundFetchResult.rawValue") }
}

@MainActor
@objc(UIOpenURLContext)
open class UIOpenURLContext: NSObject {
    open var url: URL { nashiUnimplemented("UIOpenURLContext.url") }
}

public func UIImageWriteToSavedPhotosAlbum(_ image: UIImage, _ completionTarget: Any?, _ completionSelector: Selector?, _ contextInfo: UnsafeMutableRawPointer?) {
    nashiUnimplemented("UIImageWriteToSavedPhotosAlbum(_:_:_:_:)")
}
