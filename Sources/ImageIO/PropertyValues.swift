// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
internal import Foundation

/// A property dictionary as this module reads and builds it. The public functions convert it
/// from and to CFDictionary.
typealias PropertyValues = [AnyHashable: Any]

extension CFDictionary {
    var propertyValues: PropertyValues { (self as NSDictionary) as Dictionary }
}
