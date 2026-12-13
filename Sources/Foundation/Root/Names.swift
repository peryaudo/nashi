// SPDX-License-Identifier: Apache-2.0
// Class and selector names as strings (docs/spec/Foundation/NSObject.md, D24–D27).

import ObjectiveC

public func NSClassFromString(_ aClassName: String) -> AnyClass? {
    aClassName.withCString { objc_lookUpClass($0) }
}

public func NSStringFromSelector(_ aSelector: Selector) -> String {
    aSelector.description
}

public func NSSelectorFromString(_ aSelectorName: String) -> Selector {
    Selector(aSelectorName)
}
