// SPDX-License-Identifier: Apache-2.0
// A language experiment. Rendering produces text so generic dispatch can be observed.
@MainActor
public protocol View {
    associatedtype Body: View
    @ViewBuilder var body: Body { get }
    func render() -> String
}

extension View {
    public func render() -> String { body.render() }

    public func modifier<M: ViewModifier>(_ modifier: M) -> some View {
        Modified(content: self, modifier: modifier)
    }
}

public protocol Leaf: View where Body == Self {}
extension Leaf {
    public var body: Self { self }
}

public struct Label: Leaf {
    private let text: String
    public init(_ text: String) { self.text = text }
    public func render() -> String { text }
}

public struct Group<each Content: View>: Leaf {
    private let children: (repeat each Content)
    public init(_ children: repeat each Content) {
        self.children = (repeat each children)
    }
    public func render() -> String {
        var result: [String] = []
        for child in repeat each children {
            result.append(child.render())
        }
        return result.joined()
    }
}

public enum Choice<A: View, B: View>: Leaf {
    case first(A), second(B)
    public func render() -> String {
        switch self {
        case .first(let value): value.render()
        case .second(let value): value.render()
        }
    }
}

public struct Maybe<Content: View>: Leaf {
    let content: Content?
    public func render() -> String { content?.render() ?? "" }
}

@MainActor
@resultBuilder
public enum ViewBuilder {
    public static func buildBlock<each Content: View>(_ children: repeat each Content)
        -> Group<repeat each Content> {
        Group(repeat each children)
    }
    public static func buildBlock<Content: View>(_ content: Content) -> Content { content }
    public static func buildEither<A: View, B: View>(first: A) -> Choice<A, B> { .first(first) }
    public static func buildEither<A: View, B: View>(second: B) -> Choice<A, B> { .second(second) }
    public static func buildOptional<Content: View>(_ content: Content?) -> Maybe<Content> {
        Maybe(content: content)
    }
    public static func buildExpression<Content: View>(_ content: Content) -> Content { content }
    public static func buildExpression<Content: View>(_ content: Content?) -> Maybe<Content> {
        Maybe(content: content)
    }
}

@MainActor
public protocol ViewModifier {
    associatedtype Output: View
    @ViewBuilder func body(content: ModifierContent) -> Output
}

public struct ModifierContent: Leaf {
    private let read: @MainActor () -> String
    init<V: View>(_ view: V) { read = { view.render() } }
    public func render() -> String { read() }
}

private struct Modified<Content: View, Modifier: ViewModifier>: View {
    let content: Content
    let modifier: Modifier
    var body: some View { modifier.body(content: ModifierContent(content)) }
}

@MainActor
@propertyWrapper
public struct Binding<Value> {
    private let read: @MainActor () -> Value
    private let write: @MainActor (Value) -> Void
    public init(get: @escaping @MainActor () -> Value, set: @escaping @MainActor (Value) -> Void) {
        read = get
        write = set
    }
    public var wrappedValue: Value {
        get { read() }
        nonmutating set { write(newValue) }
    }
    public var projectedValue: Self { self }
}

@MainActor
@propertyWrapper
public struct State<Value> {
    private final class Cell {
        var value: Value
        init(_ value: Value) { self.value = value }
    }
    private let cell: Cell
    public init(wrappedValue: Value) { cell = Cell(wrappedValue) }
    public var wrappedValue: Value {
        get { cell.value }
        nonmutating set { cell.value = newValue }
    }
    public var projectedValue: Binding<Value> {
        Binding(get: { wrappedValue }, set: { wrappedValue = $0 })
    }
}

public struct EnvironmentValues {
    public var heading = "Library"
    public var showBadge = true
    public init() {}
}

@MainActor
@propertyWrapper
public struct Environment<Value> {
    private let keyPath: KeyPath<EnvironmentValues, Value>
    public init(_ keyPath: KeyPath<EnvironmentValues, Value>) { self.keyPath = keyPath }
    public var wrappedValue: Value { EnvironmentValues()[keyPath: keyPath] }
}
