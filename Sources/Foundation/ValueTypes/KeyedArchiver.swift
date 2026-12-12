// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md [KAm], [KUm] and c2_root_object_key.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public let NSKeyedArchiveRootObjectKey = "root"

@objc(NSKeyedArchiver)
open class NSKeyedArchiver: NSCoder {
    open class func archivedData(withRootObject object: Any, requiringSecureCoding secure: Bool) throws -> Data {
        // Foundation/NSCoding/o9_plain_node_secure and c1_error_code_values.
        if secure && object is NSCoding && !(object is NSSecureCoding) {
            throw CocoaError(.init(rawValue: 4866))
        }
        nashiUnimplemented("NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)")
    }
}

@objc(NSKeyedUnarchiver)
open class NSKeyedUnarchiver: NSCoder {
    public init(forReadingFrom data: Data) throws {
        nashiUnimplemented("NSKeyedUnarchiver.init(forReadingFrom:)")
    }

    open var requiresSecureCoding: Bool {
        get { nashiUnimplemented("NSKeyedUnarchiver.requiresSecureCoding") }
        set { nashiUnimplemented("NSKeyedUnarchiver.requiresSecureCoding") }
    }

    open func decodeObject(forKey key: String) -> Any? {
        nashiUnimplemented("NSKeyedUnarchiver.decodeObject(forKey:)")
    }
}
