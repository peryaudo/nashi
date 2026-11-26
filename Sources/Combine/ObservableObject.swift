// SPDX-License-Identifier: Apache-2.0

/// A class whose instances have a publisher that emits before the instance changes.
public protocol ObservableObject: AnyObject {
    associatedtype ObjectWillChangePublisher: Publisher = ObservableObjectPublisher where ObjectWillChangePublisher.Failure == Never

    var objectWillChange: ObjectWillChangePublisher { get }
}

extension ObservableObject where ObjectWillChangePublisher == ObservableObjectPublisher {
    /// The publisher a conforming class gets when it declares none. It is made on the first read,
    /// kept for the object for as long as the object lives, and every set of a published property
    /// of the object, those of its superclasses included, emits on it; later reads give the same
    /// publisher.
    public var objectWillChange: ObservableObjectPublisher {
        for field in publishedFields(of: self) {
            field.claim(by: self)
        }
        return synthesizedObjectWillChange(of: self)
    }
}

/// The published properties of an object, found by reflecting its stored properties and those of
/// each superclass.
private func publishedFields(of object: AnyObject) -> [any PublishedField] {
    var fields: [any PublishedField] = []
    var mirror: Mirror? = Mirror(reflecting: object)
    while let current = mirror {
        for child in current.children {
            if let field = child.value as? any PublishedField {
                fields.append(field)
            }
        }
        mirror = current.superclassMirror
    }
    return fields
}

/// The synthesized publisher of one object. The entry is removed when a published property of
/// the object ends with the object; that of an object with none is removed once the table has
/// grown past a limit.
private final class WillChangeEntry {
    weak var object: AnyObject?
    let publisher: ObservableObjectPublisher

    init(object: AnyObject, publisher: ObservableObjectPublisher) {
        self.object = object
        self.publisher = publisher
    }
}

nonisolated(unsafe) private var willChangeEntries: [ObjectIdentifier: WillChangeEntry] = [:]
/// The number of entries at which those of deallocated objects are removed.
nonisolated(unsafe) private var willChangePruneLimit = 64

/// The synthesized publisher of the object, if it was read.
func existingObjectWillChange(of object: AnyObject) -> ObservableObjectPublisher? {
    guard let entry = willChangeEntries[ObjectIdentifier(object)], entry.object === object else {
        return nil
    }
    return entry.publisher
}

/// Removes the entry of an object that is gone.
func forgetObjectWillChange(of objectID: ObjectIdentifier) {
    if let entry = willChangeEntries[objectID], entry.object == nil {
        willChangeEntries[objectID] = nil
    }
}

private func synthesizedObjectWillChange(of object: AnyObject) -> ObservableObjectPublisher {
    if let existing = existingObjectWillChange(of: object) {
        return existing
    }
    if willChangeEntries.count >= willChangePruneLimit {
        willChangeEntries = willChangeEntries.filter { $0.value.object != nil }
        willChangePruneLimit = max(64, willChangeEntries.count * 2)
    }
    let entry = WillChangeEntry(object: object, publisher: ObservableObjectPublisher())
    willChangeEntries[ObjectIdentifier(object)] = entry
    return entry.publisher
}
