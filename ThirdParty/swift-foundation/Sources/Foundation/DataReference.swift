// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2022-2025 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
//
// The object a Data converts to and the value taken back from it, for the conversions of
// ThirdParty/swift-overlay/Sources/Foundation/DataBridging.swift. Adapted from
// swiftlang/swift-foundation, tag swift-6.4.3-RELEASE: `__NSSwiftData`,
// `__DataStorage.bridgedReference(_:)`, `Data._bridgeToObjectiveCImpl()` and
// `Data._bridgeFromObjectiveCAdoptingNativeStorageOf(_:)` of
// `Sources/FoundationEssentials/Data/Data+Bridging.swift`, which upstream compiles in Apple's
// framework build only. Changed by Nashi: it is compiled into the module Foundation, where the class
// NSData is, and reads the storage through the `package` members of Data+NashiBridging.swift; the
// object holds the value itself, and gives it back; every empty value gives one object; the mutable
// copy is that of NSData. What the conversions answer is in docs/spec/Foundation/Data.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

/// The object a Data that is not held inline converts to: it holds the value, and with it the
/// value's storage, and answers with the bytes of the value's range.
internal final class __NSSwiftData: NSData {
    let value: Data
    let storage: Data._BridgedStorage

    init(value: Data, storage: Data._BridgedStorage) {
        self.value = value
        self.storage = storage
        super.init()
    }

    required init?(coder: NSCoder) {
        nashiUnimplemented("NSData.init(coder:)")
    }

    override var length: Int {
        storage.range.count
    }

    override var bytes: UnsafeRawPointer {
        storage.base!.advanced(by: storage.range.lowerBound)
    }

    /// Itself, unless the storage was made with the deallocator `.none`.
    override func copy(with zone: NSZone? = nil) -> Any {
        storage.copyWillRetain ? self : NSData(bytes: bytes, length: length)
    }
}

extension Data {
    /// Shared by every empty value, as the framework's empty NSData is.
    private static let emptyReference = NSData()

    /// The object this value converts to.
    internal func bridgedReference() -> NSData {
        if isEmpty {
            return Data.emptyReference
        }
        if let storage = _bridgedStorage {
            return __NSSwiftData(value: self, storage: storage)
        }
        return withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
    }

    /// The value back from the object of one, nil for any other object: the value itself when its
    /// range starts at 0 and a copy of the bytes otherwise, so that the result starts at index 0.
    internal init?(adoptingStorageOf object: NSData) {
        guard let swift = object as? __NSSwiftData else {
            return nil
        }
        self = swift.storage.range.lowerBound == 0 ? swift.value : Data(swift.value)
    }
}
