// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2002-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The ICU date pattern the options of an ISO8601DateFormatter stand for. Adapted from
// swiftlang/swift-corelibs-foundation, tag swift-6.4.3-RELEASE: `__createISO8601FormatString` of
// `Sources/CoreFoundation/CFDateFormatter.c`. Changed by Nashi: written in Swift over the options
// of Sources/Foundation/Formatter/ISO8601DateFormatter.swift. What the options give is in
// docs/spec/Foundation/ISO8601DateFormatter.md (U1 to U12).
//
// The fields are visited from the lowest bit up while the bit is below the whole option value,
// so a component whose bit is the highest one set is never written: one option alone is the
// empty pattern (U10, `withYear_alone_string`, `withTime_alone_string`).

enum ISO8601Pattern {
    static func pattern(for options: ISO8601DateFormatter.Options) -> String {
        let dash = options.contains(.withDashSeparatorInDate)
        let space = options.contains(.withSpaceBetweenDateAndTime)
        let timeColon = options.contains(.withColonSeparatorInTime)
        let zoneColon = options.contains(.withColonSeparatorInTimeZone)
        let fraction = options.contains(.withFractionalSeconds)
        let time = (timeColon ? "HH:mm:ss" : "HHmmss") + (fraction ? ".SSS" : "")
        let zone = zoneColon ? "XXXXX" : "XXXX"
        let dateTimeMark = space ? " " : "'T'"

        if options.contains(.withInternetDateTime) {
            return (dash ? "yyyy-MM-dd" : "yyyyMMdd") + dateTimeMark + time + zone
        }

        var result = ""
        let all = options.rawValue
        var bit: UInt = 1
        while bit < all {
            let option = ISO8601DateFormatter.Options(rawValue: bit)
            let separator = !result.isEmpty && dash ? "-" : ""
            if options.contains(option) {
                switch option {
                case .withYear:
                    result += options.contains(.withWeekOfYear) ? "YYYY" : "yyyy"
                case .withMonth:
                    result += separator + "MM"
                case .withWeekOfYear:
                    result += separator + "'W'ww"
                case .withDay:
                    if options.contains(.withWeekOfYear) {
                        result += separator + "ee"
                    } else {
                        result += separator + (options.contains(.withMonth) ? "dd" : "DDD")
                    }
                case .withTime:
                    result += (result.isEmpty ? "" : dateTimeMark) + time
                case .withTimeZone:
                    result += zone
                default:
                    break
                }
            }
            bit <<= 1
        }
        return result
    }
}
