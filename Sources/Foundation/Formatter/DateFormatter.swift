// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/formatter and
// https://developer.apple.com/documentation/foundation/dateformatter, by type, with the one member
// the probes of Foundation/Date use: `timeZone`, which a new formatter takes from
// `NSTimeZone.default` (docs/spec/Foundation/Date.md,
// `nstimezone_default_followed_by_date_formatter`) and which `nil` sets back to that zone
// (docs/spec/Foundation/DateFormatter.md, `timeZone_set_nil`). The other members belong to the
// area Foundation/DateFormatter and are not declared.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

@objc(NSFormatter)
open class Formatter: NSObject {
}

@objc(NSDateFormatter)
open class DateFormatter: Formatter {
    private var zone: TimeZone

    public override init() {
        zone = TimeZone._default
        super.init()
    }

    open var timeZone: TimeZone! {
        get { zone }
        set { zone = newValue ?? TimeZone._default }
    }
}
