// SPDX-License-Identifier: Apache-2.0

// docs/spec/CoreText/ParagraphStyles.md.

import CoreGraphics
import Foundation
internal import NashiRuntime

public var kCTTabColumnTerminatorsAttributeName: CFString {
    nashiUnimplemented("kCTTabColumnTerminatorsAttributeName")
}

public class CTTextTab: Hashable {
    public static func == (lhs: CTTextTab, rhs: CTTextTab) -> Bool {
        nashiUnimplemented("CTTextTab.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTTextTab.hash(into:)")
    }
}

public func CTTextTabCreate(_ alignment: CTTextAlignment, _ location: Double, _ options: CFDictionary?) -> CTTextTab {
    nashiUnimplemented("CTTextTabCreate(_:_:_:)")
}

public func CTTextTabGetAlignment(_ tab: CTTextTab) -> CTTextAlignment {
    nashiUnimplemented("CTTextTabGetAlignment(_:)")
}

public func CTTextTabGetLocation(_ tab: CTTextTab) -> Double {
    nashiUnimplemented("CTTextTabGetLocation(_:)")
}

public func CTTextTabGetOptions(_ tab: CTTextTab) -> CFDictionary? {
    nashiUnimplemented("CTTextTabGetOptions(_:)")
}

public func CTTextTabGetTypeID() -> CFTypeID {
    nashiUnimplemented("CTTextTabGetTypeID()")
}
