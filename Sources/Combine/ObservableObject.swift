// SPDX-License-Identifier: Apache-2.0

/// A class whose instances have a publisher that emits before the instance changes.
public protocol ObservableObject: AnyObject {
    associatedtype ObjectWillChangePublisher: Publisher = ObservableObjectPublisher where ObjectWillChangePublisher.Failure == Never

    var objectWillChange: ObjectWillChangePublisher { get }
}

extension ObservableObject where ObjectWillChangePublisher == ObservableObjectPublisher {
    /// The publisher a conforming class gets when it declares none. It is made on the first read
    /// and connected to every published property of the object, those of its superclasses
    /// included; later reads give the same publisher.
    public var objectWillChange: ObservableObjectPublisher {
        let fields = publishedFields(of: self)
        if let existing = fields.lazy.compactMap(\.objectWillChange).first {
            return existing
        }
        guard !fields.isEmpty else {
            return objectWillChangeWithoutFields(of: self)
        }
        let publisher = ObservableObjectPublisher()
        for field in fields {
            field.objectWillChange = publisher
        }
        return publisher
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

/// The publisher of an object without published properties, kept per object for as long as the
/// object lives.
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

private func objectWillChangeWithoutFields(of object: AnyObject) -> ObservableObjectPublisher {
    let key = ObjectIdentifier(object)
    if let entry = willChangeEntries[key], entry.object === object {
        return entry.publisher
    }
    if willChangeEntries.count >= willChangePruneLimit {
        willChangeEntries = willChangeEntries.filter { $0.value.object != nil }
        willChangePruneLimit = max(64, willChangeEntries.count * 2)
    }
    let entry = WillChangeEntry(object: object, publisher: ObservableObjectPublisher())
    willChangeEntries[key] = entry
    return entry.publisher
}
