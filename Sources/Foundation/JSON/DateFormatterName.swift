// SPDX-License-Identifier: Apache-2.0
// Two classes of the area Foundation/DateFormatter, declared here as far as the area
// Foundation/JSONDecoder names them (docs/spec/Foundation/JSONDecoder.md, "What Nashi declares"):
// the payload type of `JSONDecoder.DateDecodingStrategy.formatted(_:)`, its superclass, the four
// properties the public probes of the decoder set, and the one method the strategy reads a
// string with. Declared from https://developer.apple.com/documentation/foundation/formatter,
// https://developer.apple.com/documentation/foundation/dateformatter and the pages of the five
// members. No member states a selector; the area Foundation/DateFormatter decides them and
// declares the rest.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSFormatter)
open class Formatter: NSObject {
}

@objc(NSDateFormatter)
open class DateFormatter: Formatter, @unchecked Sendable {
    open var dateFormat: String! {
        get { nashiUnimplemented("DateFormatter.dateFormat") }
        set { nashiUnimplemented("DateFormatter.dateFormat") }
    }

    open var calendar: Calendar! {
        get { nashiUnimplemented("DateFormatter.calendar") }
        set { nashiUnimplemented("DateFormatter.calendar") }
    }

    open var locale: Locale! {
        get { nashiUnimplemented("DateFormatter.locale") }
        set { nashiUnimplemented("DateFormatter.locale") }
    }

    open var timeZone: TimeZone! {
        get { nashiUnimplemented("DateFormatter.timeZone") }
        set { nashiUnimplemented("DateFormatter.timeZone") }
    }

    open func date(from string: String) -> Date? {
        nashiUnimplemented("DateFormatter.date(from:)")
    }
}
