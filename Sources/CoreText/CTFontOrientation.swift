// SPDX-License-Identifier: Apache-2.0

@frozen
public struct CTFontOrientation: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    public static var `default`: CTFontOrientation { CTFontOrientation(rawValue: 0)! }
    public static var horizontal: CTFontOrientation { CTFontOrientation(rawValue: 1)! }
    public static var vertical: CTFontOrientation { CTFontOrientation(rawValue: 2)! }

    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTFontDefaultOrientation: CTFontOrientation { CTFontOrientation(rawValue: 0)! }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTFontHorizontalOrientation: CTFontOrientation { CTFontOrientation(rawValue: 1)! }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTFontVerticalOrientation: CTFontOrientation { CTFontOrientation(rawValue: 2)! }
}

public class CTFontDescriptor {}
