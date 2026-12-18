// SPDX-License-Identifier: Apache-2.0

// The Core Foundation types that the signatures of Core Graphics name
// (docs/spec/CoreGraphics/CGColor.md, "Core Foundation types").
import NashiRuntime

public final class CFString {}

extension CFString: Equatable {
    public static func == (lhs: CFString, rhs: CFString) -> Bool {
        nashiUnimplemented("CFString.==(_:_:)")
    }
}

extension CFString: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CFString.hash(into:)")
    }
}

public final class CFDictionary {}
