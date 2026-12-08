// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nstimezone: the class by type only, and
// https://developer.apple.com/documentation/foundation/nstimezone/default, the default time zone
// of the app, which `Date.description(with:)` reads when it is given a locale
// (docs/spec/Foundation/Date.md, A17). swift-foundation keeps that zone for this property; a zone
// set does not change `TimeZone.current` (`nstimezone_default_followed_by_time_zone_current`). The
// other members of the class are not declared.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

@objc(NSTimeZone)
open class NSTimeZone: NSObject {
    open class var `default`: TimeZone {
        get {
            TimeZone._default
        }
        set {
            TimeZone._default = newValue
        }
    }
}
