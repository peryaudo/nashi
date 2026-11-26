// SPDX-License-Identifier: Apache-2.0

/// A property wrapper that publishes the values of a property of a class.
///
/// Until `projectedValue` is first read the wrapper holds its value itself, so a copy made
/// before that is independent. The first read moves the value into a `PublishedSubject`, which
/// copies made after it share.
@propertyWrapper
public struct Published<Value> {
    private enum Storage {
        case value(Value)
        case subject(PublishedSubject<Value>)
    }

    private var storage: Storage
    private var link = PublishedLink()

    public init(wrappedValue: Value) {
        storage = .value(wrappedValue)
    }

    public init(initialValue: Value) {
        storage = .value(initialValue)
    }

    /// The property wrapper attribute requires this member; the wrapper is used through the
    /// subscript below, which only a property of a class reaches.
    @available(*, unavailable, message: "@Published is only available on properties of classes")
    public var wrappedValue: Value {
        get { currentValue }
        set { store(newValue) }
    }

    /// What the compiler calls to read and write a wrapped property of a class instance. A set
    /// announces the change on the object's `objectWillChange` before it looks at the storage,
    /// so that a subscriber of `objectWillChange` that projects the property first still sees
    /// the new value delivered and stored.
    public static subscript<EnclosingSelf: AnyObject>(
        _enclosingInstance object: EnclosingSelf,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Value>,
        storage storageKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Published<Value>>
    ) -> Value {
        get { object[keyPath: storageKeyPath].currentValue }
        set {
            let link = object[keyPath: storageKeyPath].link
            if !link.claim(by: object) {
                object[keyPath: storageKeyPath].link = PublishedLink(claimedBy: object)
            }
            existingObjectWillChange(of: object)?.send()
            switch object[keyPath: storageKeyPath].storage {
            case .value:
                object[keyPath: storageKeyPath].storage = .value(newValue)
            case .subject(let subject):
                subject.deliverAndStore(newValue)
            }
        }
    }

    private var currentValue: Value {
        switch storage {
        case .value(let value): value
        case .subject(let subject): subject.value
        }
    }

    private mutating func store(_ newValue: Value) {
        switch storage {
        case .value:
            storage = .value(newValue)
        case .subject(let subject):
            subject.deliverAndStore(newValue)
        }
    }

    /// The publisher the `$` prefix of the property gives. Setting it keeps the property's own
    /// subject and its subscribers; the publisher assigned is not used.
    public var projectedValue: Published<Value>.Publisher {
        mutating get { project() }
        set { _ = project() }
    }

    private mutating func project() -> Publisher {
        switch storage {
        case .subject(let subject):
            return Publisher(subject)
        case .value(let value):
            let subject = PublishedSubject(value, link: link)
            storage = .subject(subject)
            return Publisher(subject)
        }
    }

    /// The publisher of a property marked with `@Published`.
    public struct Publisher: Combine.Publisher {
        public typealias Output = Value
        public typealias Failure = Never

        let subject: PublishedSubject<Value>

        init(_ subject: PublishedSubject<Value>) {
            self.subject = subject
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, Value == S.Input {
            subject.receive(subscriber: subscriber)
        }
    }
}

extension Published: PublishedField {
    func claim(by object: AnyObject) {
        _ = link.claim(by: object)
    }
}

extension Publisher where Failure == Never {
    /// Assigns each element to a property marked with `@Published`, for as long as that property lives.
    public func assign(to published: inout Published<Output>.Publisher) {
        subscribe(PublishedSubscriber(published.subject))
    }
}

/// A `Published` seen without its value type, so that `ObservableObject` can find the published
/// properties of an object and claim them for it.
protocol PublishedField {
    func claim(by object: AnyObject)
}

/// What a `Published` instance and its copies hold for as long as they live: the object whose
/// property it is, and the upstream subscriptions `assign(to:)` attached, which are cancelled
/// when the last of them goes. Its end also forgets the `objectWillChange` of an object that is
/// gone.
final class PublishedLink {
    private(set) weak var object: AnyObject?
    private var objectID: ObjectIdentifier?
    private var upstreams: [any Subscription] = []

    init() {}

    init(claimedBy object: AnyObject) {
        _ = claim(by: object)
    }

    deinit {
        for upstream in upstreams {
            upstream.cancel()
        }
        if let objectID {
            forgetObjectWillChange(of: objectID)
        }
    }

    /// Records the object as the owner unless another object that is alive owns it already,
    /// and tells whether the object owns it now.
    func claim(by object: AnyObject) -> Bool {
        if let owner = self.object {
            return owner === object
        }
        self.object = object
        objectID = ObjectIdentifier(object)
        return true
    }

    func attach(upstream: any Subscription) {
        upstreams.append(upstream)
        upstream.request(.unlimited)
    }
}

/// The value and the subscribers of a published property once its publisher was projected.
/// A new value is delivered first and stored last, so that the property still reads the old
/// value while subscribers receive the new one.
final class PublishedSubject<Value> {
    private(set) var value: Value
    private(set) weak var link: PublishedLink?
    private var conduits: [any SubjectConduit<Value, Never>] = []

    init(_ value: Value, link: PublishedLink) {
        self.value = value
        self.link = link
    }

    func deliverAndStore(_ newValue: Value) {
        for conduit in conduits {
            conduit.offer(newValue)
        }
        value = newValue
    }

    /// A value `assign(to:)` sets, announced on the `objectWillChange` of the property's object.
    func assign(_ newValue: Value) {
        if let object = link?.object {
            existingObjectWillChange(of: object)?.send()
        }
        deliverAndStore(newValue)
    }

    func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Value {
        let conduit = Inner(parent: self, downstream: subscriber)
        conduits.append(conduit)
        subscriber.receive(subscription: conduit)
    }

    private func remove(_ conduit: AnyObject) {
        conduits.removeAll { $0 === conduit }
    }

    /// The subscription of one subscriber. A value that arrives while the demand is zero is not
    /// kept, but marks the property's current value as owed: the next positive request delivers it.
    private final class Inner<Downstream>: SubjectConduit, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
    where Downstream: Subscriber, Downstream.Input == Value, Downstream.Failure == Never {
        private var parent: PublishedSubject?
        private var downstream: Downstream?
        private var demand = Subscribers.Demand.none
        private var deliveredCurrentValue = false

        init(parent: PublishedSubject, downstream: Downstream) {
            self.parent = parent
            self.downstream = downstream
        }

        func offer(_ value: Value) {
            guard let downstream else { return }
            guard demand > 0 else {
                deliveredCurrentValue = false
                return
            }
            deliver(value, to: downstream)
        }

        func finish(_ completion: Subscribers.Completion<Never>) {}

        func request(_ demand: Subscribers.Demand) {
            guard let parent, let downstream else { return }
            self.demand += demand
            if !deliveredCurrentValue, self.demand > 0 {
                deliver(parent.value, to: downstream)
            }
        }

        private func deliver(_ value: Value, to downstream: Downstream) {
            deliveredCurrentValue = true
            demand -= 1
            demand += downstream.receive(value)
        }

        func cancel() {
            guard let parent else { return }
            self.parent = nil
            downstream = nil
            parent.remove(self)
        }

        var description: String {
            "PublishedSubject"
        }

        var customMirror: Mirror {
            Mirror(self, children: [
                ("parent", parent as Any),
                ("downstream", downstream as Any),
                ("demand", demand),
                ("subject", parent as Any),
            ])
        }

        var playgroundDescription: Any {
            description
        }
    }
}

/// The subscriber `assign(to:)` attaches. It holds the property's subject weakly, asks for every
/// value, sets each on the property while the `Published` instance lives, and takes no notice of a
/// completion, so that the property keeps the values an upstream sends after it.
final class PublishedSubscriber<Value>: Subscriber {
    typealias Input = Value
    typealias Failure = Never

    private weak var subject: PublishedSubject<Value>?

    init(_ subject: PublishedSubject<Value>) {
        self.subject = subject
    }

    func receive(subscription: any Subscription) {
        guard let link = subject?.link else {
            subscription.cancel()
            return
        }
        link.attach(upstream: subscription)
    }

    func receive(_ input: Value) -> Subscribers.Demand {
        if let subject, subject.link != nil {
            subject.assign(input)
        }
        return .none
    }

    func receive(completion: Subscribers.Completion<Never>) {}
}
