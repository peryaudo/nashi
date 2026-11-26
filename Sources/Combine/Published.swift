// SPDX-License-Identifier: Apache-2.0

/// A property wrapper that publishes the values of a property of a class.
///
/// The value lives in a `PublishedSubject` the wrapper refers to. A copy of the wrapper shares
/// that subject once `projectedValue` has been read; before that, the first read of
/// `projectedValue` on a wrapper whose subject is shared gives it a subject of its own.
@propertyWrapper
public struct Published<Value> {
    private var subject: PublishedSubject<Value>

    public init(wrappedValue: Value) {
        subject = PublishedSubject(wrappedValue)
    }

    public init(initialValue: Value) {
        subject = PublishedSubject(initialValue)
    }

    /// The property wrapper attribute requires this member; the wrapper is used through the
    /// subscript below, which only a property of a class reaches.
    @available(*, unavailable, message: "@Published is only available on properties of classes")
    public var wrappedValue: Value {
        get { subject.value }
        set { subject.send(newValue) }
    }

    /// What the compiler calls to read and write a wrapped property of a class instance.
    public static subscript<EnclosingSelf: AnyObject>(
        _enclosingInstance object: EnclosingSelf,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Value>,
        storage storageKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Published<Value>>
    ) -> Value {
        get { object[keyPath: storageKeyPath].subject.value }
        set { object[keyPath: storageKeyPath].subject.send(newValue) }
    }

    /// The publisher the `$` prefix of the property gives. Setting it keeps the property's own
    /// subject and its subscribers; the publisher assigned is not used.
    public var projectedValue: Published<Value>.Publisher {
        mutating get { project() }
        set { _ = project() }
    }

    private mutating func project() -> Publisher {
        if !subject.isProjected, !isKnownUniquelyReferenced(&subject) {
            subject = subject.copy()
        }
        subject.isProjected = true
        return Publisher(subject)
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
    var objectWillChange: ObservableObjectPublisher? {
        get { subject.objectWillChange }
        nonmutating set { subject.objectWillChange = newValue }
    }
}

extension Publisher where Failure == Never {
    /// Assigns each element to a property marked with `@Published`, for as long as that property lives.
    public func assign(to published: inout Published<Output>.Publisher) {
        subscribe(PublishedSubscriber(published.subject))
    }
}

/// A `Published` seen without its value type, so that `ObservableObject` can find the published
/// properties of an object and connect them to its `objectWillChange`.
protocol PublishedField {
    var objectWillChange: ObservableObjectPublisher? { get nonmutating set }
}

/// The storage of one published property: its value, its subscribers, the upstream
/// subscriptions `assign(to:)` attached, and the `objectWillChange` of the object it belongs to.
/// A new value is announced on `objectWillChange`, then delivered, and stored last, so that the
/// property still reads the old value while subscribers receive the new one.
final class PublishedSubject<Value> {
    private(set) var value: Value
    var isProjected = false
    var objectWillChange: ObservableObjectPublisher?
    private var conduits: [any SubjectConduit<Value, Never>] = []
    private var upstreams: [any Subscription] = []

    init(_ value: Value) {
        self.value = value
    }

    deinit {
        for upstream in upstreams {
            upstream.cancel()
        }
    }

    /// A subject with the same value and `objectWillChange`, without subscribers or upstreams.
    func copy() -> PublishedSubject {
        let copy = PublishedSubject(value)
        copy.objectWillChange = objectWillChange
        return copy
    }

    func send(_ newValue: Value) {
        objectWillChange?.send()
        for conduit in conduits {
            conduit.offer(newValue)
        }
        value = newValue
    }

    func attach(upstream: any Subscription) {
        upstreams.append(upstream)
        upstream.request(.unlimited)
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
/// value, sets each on the property, and takes no notice of a completion, so that the property
/// keeps the values an upstream sends after it.
final class PublishedSubscriber<Value>: Subscriber {
    typealias Input = Value
    typealias Failure = Never

    private weak var subject: PublishedSubject<Value>?

    init(_ subject: PublishedSubject<Value>) {
        self.subject = subject
    }

    func receive(subscription: any Subscription) {
        guard let subject else {
            subscription.cancel()
            return
        }
        subject.attach(upstream: subscription)
    }

    func receive(_ input: Value) -> Subscribers.Demand {
        subject?.send(input)
        return .none
    }

    func receive(completion: Subscribers.Completion<Never>) {}
}
