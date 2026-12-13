// SPDX-License-Identifier: Apache-2.0
// The members of key-value coding that the Objective-C header cannot carry
// (<Foundation/NSKeyValueCoding.h>, docs/spec/Foundation/KVC.md): the mutable ordered set proxies,
// whose class is Swift's, and the constants. Declared, not yet implemented.

import ObjectiveC
internal import NashiRuntime

extension NSObject {
    @objc(mutableOrderedSetValueForKey:)
    open func mutableOrderedSetValue(forKey key: String) -> NSMutableOrderedSet {
        nashiUnimplemented("NSObject.mutableOrderedSetValue(forKey:)")
    }

    @objc(mutableOrderedSetValueForKeyPath:)
    open func mutableOrderedSetValue(forKeyPath keyPath: String) -> NSMutableOrderedSet {
        nashiUnimplemented("NSObject.mutableOrderedSetValue(forKeyPath:)")
    }
}

extension NSExceptionName {
    public static var undefinedKeyException: NSExceptionName {
        nashiUnimplemented("NSExceptionName.undefinedKeyException")
    }
}

extension NSKeyValueOperator {
    public static var averageKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.averageKeyValueOperator")
    }
    public static var countKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.countKeyValueOperator")
    }
    public static var distinctUnionOfArraysKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.distinctUnionOfArraysKeyValueOperator")
    }
    public static var distinctUnionOfObjectsKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.distinctUnionOfObjectsKeyValueOperator")
    }
    public static var distinctUnionOfSetsKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.distinctUnionOfSetsKeyValueOperator")
    }
    public static var maximumKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.maximumKeyValueOperator")
    }
    public static var minimumKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.minimumKeyValueOperator")
    }
    public static var sumKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.sumKeyValueOperator")
    }
    public static var unionOfArraysKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.unionOfArraysKeyValueOperator")
    }
    public static var unionOfObjectsKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.unionOfObjectsKeyValueOperator")
    }
    public static var unionOfSetsKeyValueOperator: NSKeyValueOperator {
        nashiUnimplemented("NSKeyValueOperator.unionOfSetsKeyValueOperator")
    }
}

public var NSKeyValueValidationError: Int {
    nashiUnimplemented("NSKeyValueValidationError")
}
