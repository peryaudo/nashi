// SPDX-License-Identifier: Apache-2.0

// docs/spec/UIKit/UIViewController.md, "Presentation styles". No page gives the raw values.

internal import NashiRuntime

public enum UIModalPresentationStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case automatic
    case none
    case fullScreen
    case pageSheet
    case formSheet
    case currentContext
    case custom
    case overFullScreen
    case overCurrentContext
    case popover

    public init?(rawValue: Int) { nashiUnimplemented("UIModalPresentationStyle.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIModalPresentationStyle.rawValue") }
}
