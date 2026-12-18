// SPDX-License-Identifier: Apache-2.0
// The value types of Foundation (Data, Date, URL, Locale, TimeZone, Calendar, JSONEncoder and the
// rest) are Apple's swift-foundation, built for the target from ThirdParty/swift-foundation by
// Sources/ObjCRuntime/build-frameworks (ADR-0041). `import Foundation` gives a client those
// modules beside the classes of the Objective-C layer, and the C library with them, as the
// Foundation of every platform does.

@_exported import CoreGraphics
@_exported import FoundationEssentials
@_exported import FoundationInternationalization
// The option sets of NSData, which Data names (ThirdParty/swift-foundation/README.md).
@_exported import _NashiDataOptions
// The C types of the formatters and NSRange, which DateFormatter names (ThirdParty/swift-foundation/README.md).
@_exported import _NashiFormatterTypes
@_exported import Glibc
