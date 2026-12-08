// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/dateformatter, by type, with the one member
// the probes of Foundation/Date use: `timeZone`, which reads `NSTimeZone.default` as it is at each
// read until a zone is set, and again once `nil` is set (docs/spec/Foundation/Date.md, A23;
// docs/spec/Foundation/DateFormatter.md, `timeZone_set_nil`). The other members belong to the
// area Foundation/DateFormatter and are not declared; the initializers are those of `Formatter`.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

@objc(NSDateFormatter)
open class DateFormatter: Formatter {
    private var zone: TimeZone?

    open var timeZone: TimeZone! {
        get { zone ?? TimeZone._default }
        set { zone = newValue }
    }
}
