// SPDX-License-Identifier: Apache-2.0
// Nashi: what Nashi's module Foundation, built with the same package name, needs of the
// representation of Data to convert between Data and NSData as Data+Bridging.swift does in the
// framework build. The object a value converts to holds the value's storage and range;
// `init(referencing:)` holds the reference's bytes as the iOS overlay does
// (swiftlang/swift, swift-5.4-RELEASE, stdlib/public/Darwin/Foundation/Data.swift,
// `__DataStorage(immutableReference:offset:)`): with no capacity, so that the storage counts as
// owned by another and a change that resizes or sets a byte copies first, and with a
// deallocator that keeps the reference alive.

#if DATA_LEGACY_ABI && !FOUNDATION_FRAMEWORK

extension Data {
    /// The storage of a value that is not held inline, valid while the value lives.
    package struct _BridgedStorage {
        /// The range of the value in the storage.
        package let range: Range<Int>
        /// The address of the byte at index 0 of the storage, or nil when it holds no bytes.
        package let base: UnsafeRawPointer?
        /// False for storage made with the deallocator `.none`, whose copy must not share it.
        package let copyWillRetain: Bool

        fileprivate init(_ storage: __DataStorage, _ range: Range<Int>) {
            self.range = range
            base = storage.bytes
            copyWillRetain = storage._copyWillRetain
        }
    }

    /// Nil for the empty value and for one held inline.
    package var _bridgedStorage: _BridgedStorage? {
        switch _representation {
        case .empty, .inline:
            return nil
        case .slice(let slice):
            return _BridgedStorage(slice.storage, slice.range)
        case .large(let large):
            return _BridgedStorage(large.storage, large.range)
        }
    }

    /// A value over `count` bytes at `bytes`, which `owner` keeps alive.
    package init(_referencing bytes: UnsafeRawPointer, count: Int, owner: AnyObject) {
        let storage = __DataStorage(offset: 0, bytes: UnsafeMutableRawPointer(mutating: bytes), capacity: 0, needToZero: false,
                                    length: count, deallocator: { _, _ in _fixLifetime(owner) })
        self.init(representation: _Representation(storage, count: count))
    }

    /// Reads a file by its path, which NSData takes as it is given: the empty path is an error of
    /// its own.
    package init(_contentsOfFile path: String, options: ReadingOptions) throws {
        try self.init(contentsOfFile: path, options: options)
    }

    /// Writes a file by its path, as `write(to:options:)` does by a URL.
    package func _write(toFile path: String, options: WritingOptions) throws {
        try writeToFile(path: path, buffer: bytes, options: options, reportProgress: true)
    }
}

#endif
