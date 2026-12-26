// SPDX-License-Identifier: Apache-2.0

// docs/spec/CoreText/ParagraphStyles.md.

import CoreGraphics
import Foundation
internal import NashiFontBackend

public let kCTTabColumnTerminatorsAttributeName: CFString = "NSTabColumnTerminatorsAttributeName"

public class CTTextTab: Hashable {
    fileprivate let alignment: CTTextAlignment
    fileprivate let location: Double
    fileprivate let options: CFDictionary?

    internal init(alignment: CTTextAlignment, location: Double, options: CFDictionary?) {
        self.alignment = alignment
        self.location = location
        self.options = options
    }

    internal var stop: HostParagraphStyle.TabStop {
        let terminators = (options as NSDictionary?)?[kCTTabColumnTerminatorsAttributeName as String]
        return .init(alignment: alignment.rawValue, location: CGFloat(location),
                     terminators: (terminators as? NSCharacterSet).map { found in
                         let characters = found as CharacterSet
                         return .init { characters.contains($0) }
                     })
    }

    public static func == (lhs: CTTextTab, rhs: CTTextTab) -> Bool {
        lhs === rhs || lhs.alignment == rhs.alignment && lhs.location == rhs.location
            && (lhs.options as NSDictionary?) == (rhs.options as NSDictionary?)
    }

    // Recorded: two equal tabs have different hashes.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}

public func CTTextTabCreate(_ alignment: CTTextAlignment, _ location: Double, _ options: CFDictionary?) -> CTTextTab {
    CTTextTab(alignment: alignment, location: location, options: options)
}

public func CTTextTabGetAlignment(_ tab: CTTextTab) -> CTTextAlignment { tab.alignment }

public func CTTextTabGetLocation(_ tab: CTTextTab) -> Double { tab.location }

public func CTTextTabGetOptions(_ tab: CTTextTab) -> CFDictionary? { tab.options }

public func CTTextTabGetTypeID() -> CFTypeID {
    UInt(bitPattern: ObjectIdentifier(CTTextTab.self))
}
