// SPDX-License-Identifier: Apache-2.0

// The module UIKit of the Nashi target (PROMPT.md §6.1), built by Sources/UIKit/build-module. Its
// presence on the search path is what makes `canImport(UIKit)` true.

@_exported import Foundation
@_exported import QuartzCore
@_exported import ImageIO
@_exported import Symbols

@_cdecl("_NashiBundleMetadata_UIKit")
@usableFromInline
func nashiUIKitBundleMetadata() -> UnsafePointer<UInt8> {
    let metadata: StaticString = "UIKit\ncom.apple.UIKitCore"
    return metadata.utf8Start
}
