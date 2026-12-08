// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/formatter and
// https://developer.apple.com/documentation/foundation/dateformatter: the two classes as the
// payload of `JSONEncoder.DateEncodingStrategy.formatted(_:)`
// (https://developer.apple.com/documentation/foundation/jsonencoder/dateencodingstrategy-swift.enum/formatted(_:)),
// with the members of `DateFormatter` the public probes of `Foundation/JSONEncoder` name and the
// one the strategy calls. Their other members are not declared
// (docs/spec/Foundation/JSONEncoder.md, "On the target").

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSFormatter)
open class Formatter: NSObject {
}

@objc(NSDateFormatter)
open class DateFormatter: Formatter {
    public override init() {
        nashiUnimplemented("DateFormatter.init")
    }

    open var dateFormat: String! {
        get { nashiUnimplemented("DateFormatter.dateFormat") }
        set { nashiUnimplemented("DateFormatter.dateFormat") }
    }

    open var locale: Locale! {
        get { nashiUnimplemented("DateFormatter.locale") }
        set { nashiUnimplemented("DateFormatter.locale") }
    }

    open var calendar: Calendar! {
        get { nashiUnimplemented("DateFormatter.calendar") }
        set { nashiUnimplemented("DateFormatter.calendar") }
    }

    open var timeZone: TimeZone! {
        get { nashiUnimplemented("DateFormatter.timeZone") }
        set { nashiUnimplemented("DateFormatter.timeZone") }
    }

    open func string(from date: Date) -> String {
        nashiUnimplemented("DateFormatter.string(from:)")
    }
}
