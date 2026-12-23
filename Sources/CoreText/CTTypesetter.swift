// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime

public class CTTypesetter: Hashable {
    public static func == (lhs: CTTypesetter, rhs: CTTypesetter) -> Bool {
        nashiUnimplemented("CTTypesetter.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTTypesetter.hash(into:)")
    }
}

public func CTTypesetterCreateWithAttributedString(_ string: CFAttributedString) -> CTTypesetter {
    nashiUnimplemented("CTTypesetterCreateWithAttributedString(_:)")
}

public func CTTypesetterCreateWithAttributedStringAndOptions(
    _ string: CFAttributedString, _ options: CFDictionary?
) -> CTTypesetter? {
    nashiUnimplemented("CTTypesetterCreateWithAttributedStringAndOptions(_:_:)")
}

public func CTTypesetterCreateLine(_ typesetter: CTTypesetter, _ stringRange: CFRange) -> CTLine {
    nashiUnimplemented("CTTypesetterCreateLine(_:_:)")
}

public func CTTypesetterCreateLineWithOffset(
    _ typesetter: CTTypesetter, _ stringRange: CFRange, _ offset: Double
) -> CTLine {
    nashiUnimplemented("CTTypesetterCreateLineWithOffset(_:_:_:)")
}

public func CTTypesetterSuggestLineBreak(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double
) -> CFIndex {
    nashiUnimplemented("CTTypesetterSuggestLineBreak(_:_:_:)")
}

public func CTTypesetterSuggestLineBreakWithOffset(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double
) -> CFIndex {
    nashiUnimplemented("CTTypesetterSuggestLineBreakWithOffset(_:_:_:_:)")
}

public func CTTypesetterSuggestClusterBreak(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double
) -> CFIndex {
    nashiUnimplemented("CTTypesetterSuggestClusterBreak(_:_:_:)")
}

public func CTTypesetterSuggestClusterBreakWithOffset(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double
) -> CFIndex {
    nashiUnimplemented("CTTypesetterSuggestClusterBreakWithOffset(_:_:_:_:)")
}

public func CTFramesetterCreateWithTypesetter(_ typesetter: CTTypesetter) -> CTFramesetter {
    nashiUnimplemented("CTFramesetterCreateWithTypesetter(_:)")
}

public func CTFramesetterGetTypesetter(_ framesetter: CTFramesetter) -> CTTypesetter {
    nashiUnimplemented("CTFramesetterGetTypesetter(_:)")
}

public func CTFrameGetPath(_ frame: CTFrame) -> CGPath {
    nashiUnimplemented("CTFrameGetPath(_:)")
}
