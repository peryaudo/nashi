// SPDX-License-Identifier: Apache-2.0
// The one member of the area Foundation/URL that the exported `URL` of swift-foundation does not
// declare outside Apple's framework build (docs/spec/Foundation/URL.md, "What Nashi declares").
// Declared from https://developer.apple.com/documentation/foundation/url/customplaygroundquicklook.

import FoundationEssentials
internal import NashiRuntime

extension URL {
    @available(*, deprecated, message: "PlaygroundQuickLook is leaving Swift; this member goes with it")
    public var customPlaygroundQuickLook: PlaygroundQuickLook {
        nashiUnimplemented("URL.customPlaygroundQuickLook")
    }
}
