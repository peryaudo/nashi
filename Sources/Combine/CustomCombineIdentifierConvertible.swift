// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A type that names the publisher stream it belongs to.
public protocol CustomCombineIdentifierConvertible {
    var combineIdentifier: CombineIdentifier { get }
}

extension CustomCombineIdentifierConvertible where Self: AnyObject {
    public var combineIdentifier: CombineIdentifier {
        nashiUnimplemented("CustomCombineIdentifierConvertible.combineIdentifier")
    }
}
