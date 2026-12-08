// SPDX-License-Identifier: Apache-2.0
// Swift's side of enumeration (docs/spec/Foundation/NSDictionary.md, D22, D23): the iterator
// https://developer.apple.com/documentation/foundation/nsfastenumerationiterator, which walks
// anything that conforms to NSFastEnumeration through `countByEnumerating(with:objects:count:)`,
// and https://developer.apple.com/documentation/foundation/nsenumerator as a Sequence of it.

import ObjectiveC
internal import NashiRuntime

public struct NSFastEnumerationIterator: IteratorProtocol {
    private let enumeration: FastEnumeration

    public init(_ enumerable: any NSFastEnumeration) {
        enumeration = FastEnumeration(enumerable)
    }

    public mutating func next() -> Any? {
        enumeration.next()
    }
}

extension NSEnumerator: Sequence {
    public func makeIterator() -> NSFastEnumerationIterator {
        NSFastEnumerationIterator(self)
    }
}

/// The state of one walk: the structure the enumerable keeps its place in and the buffer it may
/// put objects into, both at addresses that stay the same from one call to the next, as the
/// protocol asks. The enumerable writes the buffer without retaining what it puts there, so it is
/// raw memory that this side never releases. The count of mutations the first answer hands out is
/// read again before every object, so that a change of the enumerable during the walk, which
/// raises [G-En], ends the process before anything is read from storage the change may have freed.
internal final class FastEnumeration {
    private static let batch = 16

    private let enumerable: any NSFastEnumeration
    private let state: UnsafeMutablePointer<NSFastEnumerationState>
    private let buffer: UnsafeMutableRawPointer
    private var index = 0
    private var count = 0
    private var finished = false
    private var mutations: UInt?

    init(_ enumerable: any NSFastEnumeration) {
        self.enumerable = enumerable
        state = .allocate(capacity: 1)
        state.initialize(to: NSFastEnumerationState())
        buffer = .allocate(byteCount: FastEnumeration.batch * MemoryLayout<AnyObject?>.stride, alignment: MemoryLayout<AnyObject?>.alignment)
        buffer.initializeMemory(as: UInt8.self, repeating: 0, count: FastEnumeration.batch * MemoryLayout<AnyObject?>.stride)
    }

    deinit {
        state.deinitialize(count: 1)
        state.deallocate()
        buffer.deallocate()
    }

    /// Once the enumerable has answered that nothing is left, it is not asked again.
    func next() -> Any? {
        if finished {
            return nil
        }
        if index == count {
            let objects = AutoreleasingUnsafeMutablePointer<AnyObject?>(buffer.assumingMemoryBound(to: AnyObject?.self))
            count = enumerable.countByEnumerating(with: state, objects: objects, count: FastEnumeration.batch)
            index = 0
            if count == 0 {
                finished = true
                return nil
            }
        }
        checkUnchanged()
        guard let items = state.pointee.itemsPtr, let object = items[index] else {
            finished = true
            return nil
        }
        index += 1
        return object
    }

    private func checkUnchanged() {
        guard let counted = state.pointee.mutationsPtr?.pointee else {
            preconditionFailure("countByEnumerating(with:objects:count:) handed out no count of mutations")
        }
        if mutations == nil {
            mutations = counted
        } else if mutations != counted {
            nashiUnimplemented("NSFastEnumerationIterator.next()")
        }
    }
}
