// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/date/customplaygroundquicklook, which Apple's
// Foundation has and swift-foundation leaves out (docs/spec/Foundation/Date.md, "Declarations").

import FoundationEssentials
internal import NashiRuntime

extension Date {
    @available(*, deprecated, message: "PlaygroundQuickLook is leaving Swift; this member goes with it")
    public var customPlaygroundQuickLook: PlaygroundQuickLook {
        nashiUnimplemented("Date.customPlaygroundQuickLook")
    }
}
