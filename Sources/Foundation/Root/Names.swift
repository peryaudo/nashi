// SPDX-License-Identifier: Apache-2.0
// Class and selector names as strings (docs/spec/Foundation/NSObject.md).

import ObjectiveC
internal import NashiRuntime

public func NSClassFromString(_ aClassName: String) -> AnyClass? {
    nashiUnimplemented("NSClassFromString(_:)")
}

public func NSStringFromSelector(_ aSelector: Selector) -> String {
    nashiUnimplemented("NSStringFromSelector(_:)")
}

public func NSSelectorFromString(_ aSelectorName: String) -> Selector {
    nashiUnimplemented("NSSelectorFromString(_:)")
}
