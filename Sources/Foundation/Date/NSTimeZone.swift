// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nstimezone: the class by type only, and
// https://developer.apple.com/documentation/foundation/nstimezone/default, the default time zone
// of the app, which `Date.description(with:)` reads when it is given a locale
// (docs/spec/Foundation/Date.md, A17). The other members of the class are not declared.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSTimeZone)
open class NSTimeZone: NSObject {
    open class var `default`: TimeZone {
        get {
            nashiUnimplemented("NSTimeZone.default")
        }
        set {
            nashiUnimplemented("NSTimeZone.default")
        }
    }
}
