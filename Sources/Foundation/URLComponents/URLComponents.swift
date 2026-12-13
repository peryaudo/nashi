// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsurlqueryitem
// The designated initializer preserves a caller's subclass. For the base class
// it selects the concrete bridge class, which has the same instance layout
// (docs/spec/Foundation/URLComponents.md, A28 and N11).

import ObjectiveC
import FoundationEssentials

@objc(NSURLQueryItem)
open class NSURLQueryItem: NSObject, NSCopying {
    internal let item: URLQueryItem

    internal init(item: URLQueryItem) {
        self.item = item
        super.init()
    }

    /// Only a direct instance takes the concrete class name observed in A28.
    public init(name: String, value: String?) {
        item = URLQueryItem(name: name, value: value)
        super.init()
        if type(of: self) == NSURLQueryItem.self {
            object_setClass(self, _NSSwiftURLQueryItem.self)
        }
    }

    open var name: String {
        item.name
    }

    open var value: String? {
        item.value
    }

    /// A caller's subclass inherits identity copying (N11).
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}

/// The concrete item's Objective-C description includes its identity and both fields (A34).
@_cdecl("_NashiURLQueryItemDescription")
internal func urlQueryItemDescription(_ object: NSURLQueryItem) -> NSString {
    let address = UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque())
    let identity = "<\(NSStringFromClass(type(of: object))) 0x\(String(address, radix: 16))>"
    return "\(identity) {name = \(object.name), value = \(object.value ?? "(null)")}"._bridgeToObjectiveC()
}
