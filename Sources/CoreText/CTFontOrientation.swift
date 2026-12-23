// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime

public struct CTFontOrientation: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) {
        nashiUnimplemented("CTFontOrientation.init(rawValue:)")
    }

    public static var `default`: CTFontOrientation { nashiUnimplemented("CTFontOrientation.default") }
    public static var horizontal: CTFontOrientation { nashiUnimplemented("CTFontOrientation.horizontal") }
    public static var vertical: CTFontOrientation { nashiUnimplemented("CTFontOrientation.vertical") }

    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTFontDefaultOrientation: CTFontOrientation { nashiUnimplemented("CTFontOrientation.kCTFontDefaultOrientation") }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTFontHorizontalOrientation: CTFontOrientation { nashiUnimplemented("CTFontOrientation.kCTFontHorizontalOrientation") }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTFontVerticalOrientation: CTFontOrientation { nashiUnimplemented("CTFontOrientation.kCTFontVerticalOrientation") }
}

public class CTFontDescriptor {}
