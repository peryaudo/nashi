// SPDX-License-Identifier: Apache-2.0

// Declaration inventory: docs/spec/SwiftUI/FirstAppInventory.md.

@_exported import Combine
@_exported import UIKit
import Foundation
import CoreGraphics
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

@MainActor public struct Preview: Sendable {
    public enum ViewTraits {}
}

public enum PreviewLayout: Sendable {
    case fixed(width: CGFloat, height: CGFloat)
}

@MainActor public struct PreviewTrait<T>: Sendable {
    @MainActor public static func fixedLayout(width: CGFloat, height: CGFloat) -> PreviewTrait<T> where T == Preview.ViewTraits { nashiUnimplemented("PreviewTrait.fixedLayout(width:height:)") }
}

@frozen public struct Alignment: BitwiseCopyable, Equatable, Sendable {
    public var horizontal: HorizontalAlignment
    public var vertical: VerticalAlignment
    public init(horizontal: HorizontalAlignment, vertical: VerticalAlignment) { self.horizontal = horizontal; self.vertical = vertical }
    public static let center = Alignment(horizontal: .center, vertical: .center)
    public static let leading = Alignment(horizontal: .leading, vertical: .center)
    public static let trailing = Alignment(horizontal: .trailing, vertical: .center)
    public static let top = Alignment(horizontal: .center, vertical: .top)
    public static let bottom = Alignment(horizontal: .center, vertical: .bottom)
    public static let topLeading = Alignment(horizontal: .leading, vertical: .top)
    public static let topTrailing = Alignment(horizontal: .trailing, vertical: .top)
    public static let bottomLeading = Alignment(horizontal: .leading, vertical: .bottom)
    public static let bottomTrailing = Alignment(horizontal: .trailing, vertical: .bottom)
}

public protocol Animatable {}

@frozen public struct Animation: CustomDebugStringConvertible, CustomReflectable, CustomStringConvertible, Equatable, Hashable, Sendable {
    @usableFromInline internal indirect enum Curve: Hashable, Sendable {
        case standard, linear(TimeInterval), easeInOut(TimeInterval), delayed(Curve, TimeInterval)
    }
    @usableFromInline internal let curve: Curve
    public static var `default`: Animation { Animation(curve: .standard) }
    public static var linear: Animation { linear(duration: 0.35) }
    public static func linear(duration: TimeInterval) -> Animation { Animation(curve: .linear(duration)) }
    public static func easeInOut(duration: TimeInterval) -> Animation { Animation(curve: .easeInOut(duration)) }
    public func delay(_ delay: TimeInterval) -> Animation { Animation(curve: .delayed(curve, delay)) }
    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.curve == rhs.curve }
    public nonisolated func hash(into hasher: inout Hasher) { hasher.combine(curve) }
    public nonisolated var description: String { nashiUnimplemented("Animation.description") }
    public nonisolated var debugDescription: String { nashiUnimplemented("Animation.debugDescription") }
    public nonisolated var customMirror: Mirror { nashiUnimplemented("Animation.customMirror") }
}

@frozen public nonisolated struct AnyView {
    @usableFromInline internal let value: any View
    @usableFromInline internal let branch: Int?
    internal nonisolated init<V>(_ view: V, branch: Int?) where V: View {
        self.value = view
        self.branch = branch
    }
    public nonisolated init<V>(_ view: V) where V : View { self.init(view, branch: nil) }
    public nonisolated init<V>(erasing view: V) where V : View { self.init(view) }
}

@MainActor @preconcurrency public protocol App {
    associatedtype Body : Scene
    @SceneBuilder @MainActor @preconcurrency var body: Self.Body { get }
    @MainActor @preconcurrency init()
}

@frozen @propertyWrapper @dynamicMemberLookup public struct Binding<Value>: DynamicProperty {
    @usableFromInline internal let read: () -> Value
    @usableFromInline internal let write: (Value) -> Void
    @usableFromInline internal let initial: Value
    @usableFromInline internal let location: BindingLocation

    internal init(read: @escaping () -> Value, write: @escaping (Value) -> Void, initial: Value, location: BindingLocation = BindingLocation(root: BindingIdentity())) {
        self.read = read
        self.write = write
        self.initial = initial
        self.location = location
    }

    // ViewCore B3: construction reads the value once, independently of later accesses.
    @preconcurrency public init(get: @escaping @isolated(any) @Sendable () -> Value, set: @escaping @isolated(any) @Sendable (Value) -> Void) {
        // The synchronous binding API requires callers to honor the isolation of its closures.
        let read = unsafeBitCast(get, to: (@Sendable () -> Value).self)
        let write = unsafeBitCast(set, to: (@Sendable (Value) -> Void).self)
        self.init(read: read, write: write, initial: read())
    }
    public var wrappedValue: Value { get { read() } nonmutating set { write(newValue) } }
    public var projectedValue: Binding<Value> { self }
    public subscript<Subject>(dynamicMember keyPath: WritableKeyPath<Value, Subject>) -> Binding<Subject> {
        Binding<Subject>(read: { read()[keyPath: keyPath] }, write: {
            var value = read()
            value[keyPath: keyPath] = $0
            write(value)
        }, initial: initial[keyPath: keyPath], location: location.projected(.member(keyPath)))
    }
    public init(projectedValue: Binding<Value>) { self = projectedValue }
    // ViewCore B6: a nil projected write sends the previous value to the base setter.
    public init<V>(_ base: Binding<V>) where Value == V? {
        self.init(read: { base.read() }, write: { base.write($0 ?? base.read()) }, initial: base.initial, location: base.location.projected(.optional))
    }
    public init?(_ base: Binding<Value?>) {
        guard let initial = base.read() else { return nil }
        self.init(read: { base.read()! }, write: { base.write($0) }, initial: initial, location: base.location.projected(.unwrapped))
    }
    // ViewCore B6: a value of the wrong underlying type fails the cast.
    public init<V>(_ base: Binding<V>) where Value == AnyHashable, V : Hashable {
        self.init(read: { AnyHashable(base.read()) }, write: { base.write($0.base as! V) }, initial: AnyHashable(base.initial), location: base.location.projected(.hashable))
    }
    public static func constant(_ value: Value) -> Binding<Value> {
        Binding(read: { value }, write: { _ in }, initial: value, location: BindingLocation(root: nil))
    }
}

public nonisolated struct Button<Label>: View where Label : View {
    internal let action: @MainActor () -> Void
    internal let label: Label
    @preconcurrency public nonisolated init(action: @escaping @MainActor () -> Void, @ViewBuilder label: () -> Label) { self.action = action; self.label = label() }
    public var body: some View { TapLayoutView(content: label, count: 1, action: .button(action), isButton: true, tintsShapes: true) }
}

public nonisolated struct CircularProgressViewStyle: ProgressViewStyle {
    public nonisolated init() {}
    public nonisolated init(tint: Color) { nashiUnimplemented("CircularProgressViewStyle.init(tint:)") }
}

public struct ColumnNavigationViewStyle: NavigationViewStyle {}

@frozen public nonisolated struct Color: CustomStringConvertible, Equatable, Hashable, ShapeStyle, Sendable {
    @usableFromInline internal let color: UIColor?
    public init(_ color: UIColor) { self.color = color }
    private init(semanticRed: Void) { color = nil }
    public static var clear: Color { Color(.clear) }
    public static var red: Color { Color(semanticRed: ()) }
    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        guard let left = lhs.color, let right = rhs.color else { nashiUnimplemented("Color.== (semantic red)") }
        return left.isEqual(right)
    }
    public nonisolated func hash(into hasher: inout Hasher) {
        guard let color else { nashiUnimplemented("Color.hash(into:) (semantic red)") }
        hasher.combine(color.hash)
    }
    public nonisolated var description: String { nashiUnimplemented("Color.description") }
}

public enum ColorScheme: CaseIterable, Equatable, Hashable, Sendable {
    public static var allCases: [ColorScheme] { [.light, .dark] }
    case dark
    case light
}

@frozen public enum ContentMode: BitwiseCopyable, CaseIterable, Equatable, Hashable, Sendable {
    public static var allCases: [ContentMode] { [.fit, .fill] }
    case fit
    case fill
}

public enum CoordinateSpace: Equatable, Hashable {
    case global
    case local
    case named(AnyHashable)
    public var isGlobal: Bool { self == .global }
    public var isLocal: Bool { self == .local }
}

public protocol CoordinateSpaceProtocol {
    var coordinateSpace: CoordinateSpace { get }
}

public struct GlobalCoordinateSpace: CoordinateSpaceProtocol {
    public init() {  }
    public var coordinateSpace: CoordinateSpace { .global }
}

public extension CoordinateSpaceProtocol where Self == GlobalCoordinateSpace {
    static var global: GlobalCoordinateSpace { GlobalCoordinateSpace() }
}

public struct LocalCoordinateSpace: CoordinateSpaceProtocol {
    public init() {  }
    public var coordinateSpace: CoordinateSpace { .local }
}

public extension CoordinateSpaceProtocol where Self == LocalCoordinateSpace {
    static var local: LocalCoordinateSpace { LocalCoordinateSpace() }
}

public enum ContentSizeCategory: CaseIterable, Equatable, Hashable, Sendable {
    case extraSmall
    case small
    case medium
    case large
    case extraLarge
    case extraExtraLarge
    case extraExtraExtraLarge
    case accessibilityMedium
    case accessibilityLarge
    case accessibilityExtraLarge
    case accessibilityExtraExtraLarge
    case accessibilityExtraExtraExtraLarge
}

public struct DefaultNavigationViewStyle: NavigationViewStyle {
    public init() {}
}

public nonisolated struct Divider {
    public nonisolated init() {}
}

@frozen public struct Transaction {}

public protocol DynamicProperty {
    mutating func update()
}

@frozen public enum Edge: BitwiseCopyable, Equatable, Hashable, Sendable, CaseIterable, RawRepresentable {
    case top, leading, bottom, trailing

    public typealias RawValue = Int8
    public typealias AllCases = [Edge]
    public static let allCases: [Edge] = [.top, .leading, .bottom, .trailing]
    public var rawValue: Int8 { switch self { case .top: 0; case .leading: 1; case .bottom: 2; case .trailing: 3 } }
    public init?(rawValue: Int8) {
        guard Self.allCases.indices.contains(Int(rawValue)) else { return nil }
        self = Self.allCases[Int(rawValue)]
    }
    @frozen public struct Set: BitwiseCopyable, Equatable, Sendable, OptionSet {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public init(_ e: Edge) { self.init(rawValue: 1 << e.rawValue) }
        public static let top = Set(.top)
        public static let leading = Set(.leading)
        public static let bottom = Set(.bottom)
        public static let trailing = Set(.trailing)
        public static let horizontal: Set = [.leading, .trailing]
        public static let vertical: Set = [.top, .bottom]
        public static let all: Set = [.horizontal, .vertical]
    }
}

@frozen public struct EdgeInsets: Animatable, BitwiseCopyable, Equatable, Sendable {
    public var top: CGFloat
    public var leading: CGFloat
    public var bottom: CGFloat
    public var trailing: CGFloat
    public init() { self.init(top: 0, leading: 0, bottom: 0, trailing: 0) }
    public init(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) { self.top = top; self.leading = leading; self.bottom = bottom; self.trailing = trailing }
}

@frozen public nonisolated struct EmptyView: BitwiseCopyable, Sendable, View {
    public nonisolated init() {  }
    public var body: Never { return nashiUnimplemented("EmptyView.body") }
}

@frozen @propertyWrapper public struct Environment<Value>: DynamicProperty {
    @usableFromInline internal var storage: EnvironmentStorage<Value>
    public init(_ keyPath: KeyPath<EnvironmentValues, Value>) { storage = EnvironmentStorage(keyPath) }
    public var wrappedValue: Value { storage.read() }
}

public protocol EnvironmentalModifier : ViewModifier where Self.Body == Never {
    nonisolated func resolve(in environment: EnvironmentValues) -> Self.ResolvedModifier
    associatedtype ResolvedModifier : ViewModifier
}

public protocol EnvironmentKey {
    static var defaultValue: Self.Value { get }
    associatedtype Value
}

private protocol StoredEnvironmentValue: AnyObject {
    func sameValue(as other: any StoredEnvironmentValue, structural: Bool) -> Bool
}

private final class EnvironmentEntry<Value>: StoredEnvironmentValue {
    let value: Value
    init(_ value: Value) { self.value = value }
    func sameValue(as other: any StoredEnvironmentValue, structural: Bool) -> Bool {
        guard let other = other as? EnvironmentEntry<Value> else { return false }
        return self === other || equalEnvironmentValue(value, other.value, structural: structural)
    }
}

public struct EnvironmentValues: CustomStringConvertible {
    private var values: [ObjectIdentifier: any StoredEnvironmentValue] = [:]
    public init() {}
    // docs/spec/SwiftUI/Sheet.md, "Under an accessibility client": the client's value wins over the
    // app's write, except in the update that installs the content reading it.
    internal var servesAccessibilityClient = false
    internal var holdsAccessibilityWrites = false
    private var writtenAccessibilityEnabled: Bool?
    public var accessibilityEnabled: Bool {
        get {
            if servesAccessibilityClient && !holdsAccessibilityWrites { return true }
            return writtenAccessibilityEnabled ?? servesAccessibilityClient
        }
        set { writtenAccessibilityEnabled = newValue }
    }
    // What a presentation hands on when it takes the client's value in place of the app's.
    internal mutating func dropAccessibilityWrite() {
        if servesAccessibilityClient { writtenAccessibilityEnabled = nil }
    }
    public var colorScheme: ColorScheme = .light
    public var isEnabled = true
    public var layoutDirection: LayoutDirection = .leftToRight
    public var locale: Locale = Locale(identifier: "")
    public var sizeCategory: ContentSizeCategory = .large
    public var font: Font? = nil
    public var multilineTextAlignment: TextAlignment = .leading
    /// Whether the view is in a button's label, whose unpainted shapes take the tint.
    internal var isButtonLabel = false
    internal var tint: Color? = nil
    public subscript<K>(key: K.Type) -> K.Value where K : EnvironmentKey {
        get {
            guard let stored = values[ObjectIdentifier(key)] else {
                if let lookup = EvaluationContext.environmentLookup.value { return lookup.defaultValue(for: key) }
                return K.defaultValue
            }
            return (stored as! EnvironmentEntry<K.Value>).value
        }
        set { values[ObjectIdentifier(key)] = EnvironmentEntry(newValue) }
    }
    internal func sameAssignments(as other: Self, structural: Bool) -> Bool {
        guard isEnabled == other.isEnabled, accessibilityEnabled == other.accessibilityEnabled, colorScheme == other.colorScheme,
              servesAccessibilityClient == other.servesAccessibilityClient,
              holdsAccessibilityWrites == other.holdsAccessibilityWrites,
              layoutDirection == other.layoutDirection, locale == other.locale, sizeCategory == other.sizeCategory,
              font == other.font, multilineTextAlignment == other.multilineTextAlignment, isButtonLabel == other.isButtonLabel,
              tint.map(\.color) == other.tint.map(\.color),
              values.count == other.values.count else { return false }
        return values.allSatisfy { key, value in
            guard let otherValue = other.values[key] else { return false }
            return value.sameValue(as: otherValue, structural: structural)
        }
    }
    public nonisolated var description: String {
        "EnvironmentValues(accessibilityEnabled: \(accessibilityEnabled), colorScheme: \(colorScheme), layoutDirection: \(layoutDirection), locale: \(locale), sizeCategory: \(sizeCategory), customValues: \(values))"
    }
}

@frozen public nonisolated struct EquatableView<Content> where Content : Equatable, Content : View {
    public nonisolated init(content: Content) { self.content = content }
    public var content: Content
}

@frozen public struct FillStyle: BitwiseCopyable, Equatable, Sendable {
    public init(eoFill: Bool = false, antialiased: Bool = true) {
        isEOFilled = eoFill
        isAntialiased = antialiased
    }
    public var isEOFilled: Bool
    public var isAntialiased: Bool
}

@frozen public struct Font: Equatable, Hashable, Sendable {
    @frozen public struct Weight: BitwiseCopyable, Equatable, Hashable, Sendable {
        @usableFromInline internal let value: Int
        public static var light: Weight { Weight(value: -1) }
        public static var regular: Weight { Weight(value: 0) }
        public static var semibold: Weight { Weight(value: 1) }
        public static var bold: Weight { Weight(value: 2) }
        public static var ultraLight: Weight { nashiUnimplemented("Font.Weight.ultraLight") }
        public static var thin: Weight { nashiUnimplemented("Font.Weight.thin") }
        public static var medium: Weight { nashiUnimplemented("Font.Weight.medium") }
        public static var heavy: Weight { nashiUnimplemented("Font.Weight.heavy") }
        public static var black: Weight { nashiUnimplemented("Font.Weight.black") }
    }
    public enum Design: Equatable, Hashable, Sendable {
        case `default`
        case serif
        case rounded
        case monospaced
    }
    @usableFromInline internal var name: String
    @usableFromInline internal var fixedSize: CGFloat?
    @usableFromInline internal var isSystem = false
    @usableFromInline internal var emphasis = false
    @usableFromInline internal var explicitWeight: Weight?
    public static var largeTitle: Font { Font(name: "largeTitle") }
    public static var title: Font { Font(name: "title") }
    public static var title2: Font { Font(name: "title2") }
    public static var title3: Font { Font(name: "title3") }
    public static var headline: Font { Font(name: "headline") }
    public static var body: Font { Font(name: "body") }
    public static var subheadline: Font { Font(name: "subheadline") }
    public static var callout: Font { Font(name: "callout") }
    public static var footnote: Font { Font(name: "footnote") }
    public static var caption: Font { Font(name: "caption") }
    public static var caption2: Font { Font(name: "caption2") }
    public static func custom(_ name: String, fixedSize: CGFloat) -> Font { Font(name: name, fixedSize: fixedSize) }
    public static func system(size: CGFloat, weight: Font.Weight? = nil, design: Font.Design? = nil) -> Font {
        guard size.isFinite, size > 0, design == nil || design == .default else {
            nashiUnimplemented("Font.system(size:weight:design:)")
        }
        return Font(name: "", fixedSize: size, isSystem: true, explicitWeight: weight)
    }
    public func bold() -> Font {
        var result = self
        result.emphasis = true
        result.explicitWeight = nil
        return result
    }
    public func weight(_ weight: Weight) -> Font {
        var result = self
        result.explicitWeight = weight
        result.emphasis = false
        return result
    }
}

public struct ForEach<Data, ID, Content> where Data : RandomAccessCollection, ID : Hashable {
    internal let id: KeyPath<Data.Element, ID>
    internal let constantRange: Bool
    internal var closureOwner: WeakNode?
    public init(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) where Data.Element : Identifiable, ID == Data.Element.ID, Content : View {
        self.init(data, id: \.id, content: content)
    }
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder content: @escaping (Data.Element) -> Content) where Content : View {
        self.data = data
        self.content = content
        self.id = id
        self.constantRange = false
        self.closureOwner = EvaluationContext.closureOwner
    }
    public init(_ data: Range<Int>, @ViewBuilder content: @escaping (Int) -> Content) where Data == Range<Int>, ID == Int, Content : View {
        self.data = data
        self.content = content
        self.id = \.self
        self.constantRange = true
        self.closureOwner = EvaluationContext.closureOwner
    }
    public var data: Data
    public var content: (Data.Element) -> Content {
        didSet { closureOwner = EvaluationContext.closureOwner }
    }
}

public struct GeometryProxy {
    internal let rect: CGRect
    public let safeAreaInsets: EdgeInsets
    public var size: CGSize { rect.size }
    public func frame(in coordinateSpace: some CoordinateSpaceProtocol) -> CGRect { frame(in: coordinateSpace.coordinateSpace) }
    @_disfavoredOverload public func frame(in coordinateSpace: CoordinateSpace) -> CGRect { coordinateSpace.isLocal ? CGRect(origin: .zero, size: size) : rect }
}

@frozen public nonisolated struct GeometryReader<Content> where Content : View {
    @usableFromInline internal let content: (GeometryProxy) -> Content
    @usableFromInline internal let closureOwner: WeakNode?
    public nonisolated init(@ViewBuilder content: @escaping (GeometryProxy) -> Content) {
        self.content = content
        self.closureOwner = EvaluationContext.closureOwner
    }
}

@frozen public struct Group<Content> {
    @usableFromInline internal let content: Content
    public nonisolated init(@ViewBuilder content: () -> Content) where Content : View { self.content = content() }
}

public struct GroupedListStyle: ListStyle {
    public init() {}
}

public struct InsetGroupedListStyle: ListStyle {
    public init() {}
}

public struct PlainListStyle: ListStyle {
    public init() {}
}

@frozen public struct HorizontalAlignment: BitwiseCopyable, Equatable, Sendable {
    @usableFromInline internal let fraction: CGFloat
    public static let leading = HorizontalAlignment(fraction: 0.0)
    public static let center = HorizontalAlignment(fraction: 0.5)
    public static let trailing = HorizontalAlignment(fraction: 1.0)
}

@frozen public nonisolated struct HStack<Content> where Content : View {
    @usableFromInline internal let alignment: VerticalAlignment
    @usableFromInline internal let content: Content
    @usableFromInline internal let spacing: CGFloat?
    public nonisolated init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) { self.alignment = alignment; self.content = content(); self.spacing = spacing }
}

@frozen public nonisolated struct Image: Equatable, Sendable {
    public enum ResizingMode: Equatable, Hashable, Sendable {
        case stretch
        case tile
    }
    @usableFromInline internal let image: UIImage
    @usableFromInline internal var caps: EdgeInsets?
    @usableFromInline internal var mode: ResizingMode = .stretch
    public init(uiImage: UIImage) { image = uiImage }
    public func resizable(capInsets: EdgeInsets = EdgeInsets(), resizingMode: Image.ResizingMode = .stretch) -> Image {
        var copy = self
        copy.caps = capInsets
        copy.mode = resizingMode
        return copy
    }
    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.image === rhs.image && lhs.caps == rhs.caps && lhs.mode == rhs.mode
    }
}

public protocol InsettableShape : Shape {
    nonisolated func inset(by amount: CGFloat) -> Self.InsetShape
    associatedtype InsetShape : InsettableShape
}

public enum LayoutDirection: CaseIterable, Equatable, Hashable, Sendable {
    public static var allCases: [LayoutDirection] { [.leftToRight, .rightToLeft] }
    case leftToRight
    case rightToLeft
}

public nonisolated struct List<SelectionValue, Content>: View where SelectionValue : Hashable, Content : View {
    internal let content: Content
    public nonisolated init(@ViewBuilder content: () -> Content) where SelectionValue == Never { self.content = content() }
    public nonisolated init<Data, ID, RowContent>(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where SelectionValue == Never, Content == ForEach<Data, ID, RowContent>, Data: RandomAccessCollection, ID: Hashable, RowContent: View { content = ForEach(data, id: id, content: rowContent) }
    public nonisolated init<Data, RowContent>(_ data: Data, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where SelectionValue == Never, Content == ForEach<Data, Data.Element.ID, RowContent>, Data: RandomAccessCollection, RowContent: View, Data.Element: Identifiable { content = ForEach(data, content: rowContent) }
    public nonisolated init<RowContent>(_ data: Range<Int>, @ViewBuilder rowContent: @escaping (Int) -> RowContent) where SelectionValue == Never, Content == ForEach<Range<Int>, Int, RowContent>, RowContent: View { content = ForEach(data, content: rowContent) }
    public nonisolated var body: some View { ListLayoutView(content: content) }
}

public protocol ListStyle {}

extension ListStyle where Self == GroupedListStyle {
    public static var grouped: GroupedListStyle { GroupedListStyle() }
}

extension ListStyle where Self == InsetGroupedListStyle {
    public static var insetGrouped: InsetGroupedListStyle { InsetGroupedListStyle() }
}

extension ListStyle where Self == PlainListStyle {
    public static var plain: PlainListStyle { PlainListStyle() }
}

@frozen public struct LocalizedStringKey: Equatable, ExpressibleByStringInterpolation {
    public struct StringInterpolation: StringInterpolationProtocol {
        internal var parts: [String] = []
        internal var arguments: [any CVarArg] = []
        public init(literalCapacity: Int, interpolationCount: Int) {}
        public mutating func appendInterpolation<T>(_ value: T) {
            let specifier: String
            switch value {
            case let boolean as Bool where type(of: value) == Bool.self:
                appendInterpolation(String(boolean))
                return
            case let character as Character:
                appendInterpolation(String(character))
                return
            case is Int, is Int64: specifier = "%lld"
            case is UInt, is UInt64: specifier = "%llu"
            case is Int8, is Int16, is Int32: specifier = "%d"
            case is UInt8, is UInt16, is UInt32: specifier = "%u"
            case is Float: specifier = "%f"
            case is Double: specifier = "%lf"
            case let number as CGFloat:
                appendInterpolation(Double(number), specifier: "%lf")
                return
            case let string as Substring:
                appendInterpolation(String(string))
                return
            case let string as String:
                appendInterpolation(string)
                return
            default: nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:)")
            }
            appendInterpolation(value, specifier: specifier)
        }
        public mutating func appendInterpolation<T>(_ value: T, specifier: String) {
            if T.self == CGFloat.self, let number = value as? CGFloat {
                parts.append(specifier)
                arguments.append(Double(number))
                return
            }
            guard let argument = value as? any CVarArg else {
                nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:specifier:)")
            }
            parts.append(specifier)
            arguments.append(argument)
        }
        public mutating func appendLiteral(_ literal: String) {
            parts.append(literal.replacingOccurrences(of: "%", with: "%%"))
        }
        public mutating func appendInterpolation(_ string: String) {
            parts.append("%@")
            arguments.append(string)
        }
    }
    @usableFromInline internal final class InterpolationIdentity {}
    @usableFromInline internal let key: String
    @usableFromInline internal let arguments: [any CVarArg]
    @usableFromInline internal let identity: InterpolationIdentity?
    public init(_ value: String) {
        key = value
        arguments = []
        identity = nil
    }
    public init(stringLiteral value: String) { self.init(value) }
    public init(stringInterpolation: StringInterpolation) {
        key = stringInterpolation.parts.joined()
        arguments = stringInterpolation.arguments
        identity = arguments.isEmpty ? nil : InterpolationIdentity()
    }
    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.key == rhs.key && lhs.identity === rhs.identity
    }
}

@frozen public struct ModifiedContent<Content, Modifier> {
    public nonisolated init(content: Content, modifier: Modifier) { self.content = content; self.modifier = modifier }
    public var content: Content
    public var modifier: Modifier
}

internal struct NavigationElement: Equatable, Hashable {
    let value: Any
    let hashable: AnyHashable
    let type: ObjectIdentifier
    let codable: Bool
    init<V: Hashable>(_ value: V, codable: Bool) {
        self.value = value
        hashable = AnyHashable(value)
        type = ObjectIdentifier(V.self)
        self.codable = codable
    }
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.type == rhs.type && lhs.hashable == rhs.hashable && lhs.codable == rhs.codable
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(type)
        hasher.combine(hashable)
        hasher.combine(codable)
    }
}

public nonisolated struct NavigationLink<Label, Destination>: View where Label: View, Destination: View {
    internal let label: Label
    internal let target: NavigationTarget?
    public nonisolated init(destination: Destination, @ViewBuilder label: () -> Label) {
        self.label = label(); target = .destination(AnyView(destination))
    }
    public nonisolated init<P>(value: P?, @ViewBuilder label: () -> Label) where P : Decodable, P : Encodable, P : Hashable, Destination == Never {
        self.label = label(); target = value.map { .value(NavigationElement($0, codable: true)) }
    }
    public nonisolated init<P>(value: P?, @ViewBuilder label: () -> Label) where P: Hashable, Destination == Never {
        self.label = label(); target = value.map { .value(NavigationElement($0, codable: false)) }
    }
    public nonisolated init(@ViewBuilder destination: () -> Destination, @ViewBuilder label: () -> Label) {
        self.init(destination: destination(), label: label)
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, @ViewBuilder destination: () -> Destination) where Label == Text {
        self.init(destination: destination(), label: { Text(titleKey) })
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, @ViewBuilder destination: () -> Destination) where Label == Text, S: StringProtocol {
        self.init(destination: destination(), label: { Text(title) })
    }
    public nonisolated init<P>(_ titleKey: LocalizedStringKey, value: P?) where Label == Text, Destination == Never, P: Hashable {
        self.init(value: value, label: { Text(titleKey) })
    }
    public nonisolated init<P>(_ titleKey: LocalizedStringKey, value: P?) where Label == Text, Destination == Never, P : Decodable, P : Encodable, P : Hashable {
        self.init(value: value, label: { Text(titleKey) })
    }
    @_disfavoredOverload public nonisolated init<S, P>(_ title: S, value: P?) where Label == Text, Destination == Never, S: StringProtocol, P: Hashable {
        self.init(value: value, label: { Text(title) })
    }
    @_disfavoredOverload public nonisolated init<S, P>(_ title: S, value: P?) where Label == Text, Destination == Never, S: StringProtocol, P : Decodable, P : Encodable, P : Hashable {
        self.init(value: value, label: { Text(title) })
    }
    public var body: some View { NavigationLinkView(label: label, target: target) }
}

public struct NavigationPath: Equatable {
    internal var elements: [NavigationElement]
    public init() { elements = [] }
    public init<S>(_ elements: S) where S: Sequence, S.Element : Decodable, S.Element : Encodable, S.Element : Hashable {
        self.elements = elements.map { NavigationElement($0, codable: true) }
    }
    public init<S>(_ elements: S) where S: Sequence, S.Element: Hashable {
        self.elements = elements.map { NavigationElement($0, codable: false) }
    }
    public var count: Int { elements.count }
    public mutating func removeLast(_ k: Int = 1) {
        precondition(k <= count)
        if k > 0 { elements.removeLast(k) }
    }
    public var isEmpty: Bool { elements.isEmpty }
    public mutating func append<V>(_ value: V) where V : Decodable, V : Encodable, V : Hashable { elements.append(NavigationElement(value, codable: true)) }
    public mutating func append<V>(_ value: V) where V: Hashable { elements.append(NavigationElement(value, codable: false)) }
    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.elements == rhs.elements }
}

public nonisolated struct NavigationStack<Data, Root>: View where Root: View {
    internal let root: Root
    internal let path: Binding<NavigationPath>?
    internal let elementType: ObjectIdentifier?
    public nonisolated init(@ViewBuilder root: () -> Root) where Data == NavigationPath {
        self.root = root(); path = nil; elementType = nil
    }
    public nonisolated init(path: Binding<NavigationPath>, @ViewBuilder root: () -> Root) where Data == NavigationPath {
        self.root = root(); self.path = path; elementType = nil
    }
    public nonisolated init(path: Binding<Data>, @ViewBuilder root: () -> Root) where Data: MutableCollection, Data: RandomAccessCollection, Data: RangeReplaceableCollection, Data.Element: Hashable {
        self.root = root()
        elementType = ObjectIdentifier(Data.Element.self)
        self.path = Binding(read: { NavigationPath(path.read()) }, write: { newPath in
            var data = Data()
            data.append(contentsOf: newPath.elements.map { $0.value as! Data.Element })
            path.write(data)
        }, initial: NavigationPath(path.initial), location: path.location)
    }
    public var body: some View { NavigationStackView(root: root, path: path, elementType: elementType) }
}

public nonisolated struct NavigationView<Content>: View where Content: View {
    internal let content: Content
    public nonisolated init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { nashiUnimplemented("NavigationView.body") }
}

public protocol NavigationViewStyle {}

extension NavigationViewStyle where Self == DefaultNavigationViewStyle {
    public static var automatic: DefaultNavigationViewStyle { DefaultNavigationViewStyle() }
}

extension NavigationViewStyle where Self == ColumnNavigationViewStyle {
    public static var columns: ColumnNavigationViewStyle { ColumnNavigationViewStyle() }
}

extension NavigationViewStyle where Self == StackNavigationViewStyle {
    public static var stack: StackNavigationViewStyle { StackNavigationViewStyle() }
}

@frozen public nonisolated struct Path: CustomStringConvertible, Equatable, LosslessStringConvertible, Shape, Sendable {
    @usableFromInline internal var elements: [Element] = []
    @usableFromInline internal var representation: Representation = .empty
    @usableFromInline internal var rectangleBounds: CGRect? = nil
    @usableFromInline internal var roundedBounds: CGRect? = nil
    @usableFromInline internal enum Representation: Equatable, Sendable {
        case empty, rectangle, rounded, degenerateRounded, elements
    }

    public init() {}
    public init(_ callback: (inout Path) -> ()) { callback(&self) }
    public init(_ path: CGPath) { nashiUnimplemented("Path.init(_:)") }
    public init(_ rect: CGRect) {
        addRect(rect)
        rectangleBounds = CGRect(origin: rect.origin, size: CGSize(width: rect.width, height: rect.height))
    }
    public mutating func move(to end: CGPoint) {
        guard end.x.isFinite && end.y.isFinite else { nashiUnimplemented("Path.move(to:)") }
        append(.move(to: end))
    }
    public mutating func addLine(to end: CGPoint) {
        guard !elements.isEmpty, end.x.isFinite && end.y.isFinite else { nashiUnimplemented("Path.addLine(to:)") }
        append(.line(to: end))
    }
    private mutating func append(_ element: Element) {
        representation = .elements
        rectangleBounds = nil
        roundedBounds = nil
        elements.append(element)
    }
    public func contains(_ p: CGPoint, eoFill: Bool = false) -> Bool {
        containsForHitTesting(p, evenOdd: eoFill)
    }
    public mutating func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) {
        let points = [
            CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY)
        ].map { $0.applying(transform) }
        representation = elements.isEmpty && transform.b == 0 && transform.c == 0 &&
            transform.a > 0 && transform.d > 0 ? .rectangle : .elements
        rectangleBounds = representation == .rectangle ? rect.applying(transform) : nil
        roundedBounds = nil
        elements += [.move(to: points[0]), .line(to: points[1]), .line(to: points[2]), .line(to: points[3]), .closeSubpath]
    }
    public nonisolated var body: AnyView { AnyView(DefaultShapeBody(shape: self)) }
    public nonisolated func path(in rect: CGRect) -> Path { self }
    public var isEmpty: Bool { elements.isEmpty }
    public func forEach(_ body: (Path.Element) -> Void) { elements.forEach(body) }

    @frozen public enum Element: BitwiseCopyable, Equatable, Sendable {
        case move(to: CGPoint)
        case line(to: CGPoint)
        case quadCurve(to: CGPoint, control: CGPoint)
        case curve(to: CGPoint, control1: CGPoint, control2: CGPoint)
        case closeSubpath
    }
}

public nonisolated struct Picker<Label, SelectionValue, Content>: View where Label : View, SelectionValue : Hashable, Content : View {
    public nonisolated init(_ titleKey: LocalizedStringKey, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) where Label == Text { self.selection = selection; self.content = content() }
    public nonisolated init<S>(_ title: S, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) where Label == Text, S: StringProtocol { self.selection = selection; self.content = content() }
    internal let selection: Binding<SelectionValue>
    internal let content: Content
    public var body: some View { return nashiUnimplemented("Picker.body", returning: EmptyView.self) }
}

public protocol PickerStyle {}

extension PickerStyle where Self == SegmentedPickerStyle {
    public static var segmented: SegmentedPickerStyle { SegmentedPickerStyle() }
}

public protocol PreferenceKey {
    static var defaultValue: Self.Value { get }
    static func reduce(value: inout Self.Value, nextValue: () -> Self.Value)
    associatedtype Value
}

@MainActor @preconcurrency public protocol PreviewProvider {
    associatedtype Previews : View
    @ViewBuilder @MainActor @preconcurrency static var previews: Self.Previews { get }
}

public nonisolated struct ProgressView<Label, CurrentValueLabel>: View where Label : View, CurrentValueLabel : View {
    public nonisolated init() where Label == EmptyView, CurrentValueLabel == EmptyView {}
    public var body: some View { CircularIndicator() }
}

@MainActor @preconcurrency public protocol ProgressViewStyle {}

extension ProgressViewStyle where Self == CircularProgressViewStyle {
    public nonisolated static var circular: CircularProgressViewStyle { CircularProgressViewStyle() }
}

@frozen public nonisolated struct Rectangle: BitwiseCopyable, InsettableShape, Sendable {
    public init() {  }
    public nonisolated var body: AnyView { AnyView(DefaultShapeBody(shape: self)) }
    public nonisolated func path(in rect: CGRect) -> Path { Path(rect) }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape { InsetRectangle(amount: amount) }
}

public enum RoundedCornerStyle: Equatable, Hashable, Sendable {
    case circular
    case continuous
}

@frozen public nonisolated struct RoundedRectangle: InsettableShape, Sendable {
    public init(cornerRadius: CGFloat, style: RoundedCornerStyle = .continuous) {
        self.init(cornerSize: CGSize(width: cornerRadius, height: cornerRadius), style: style)
    }
    public init(cornerSize: CGSize, style: RoundedCornerStyle = .continuous) {
        self.cornerSize = cornerSize
        self.style = style
    }
    public var cornerSize: CGSize
    public var style: RoundedCornerStyle
    public nonisolated var body: AnyView { AnyView(DefaultShapeBody(shape: self)) }
    public nonisolated func path(in rect: CGRect) -> Path {
        Path { $0.addRoundedRect(in: rect, cornerSize: cornerSize, style: style) }
    }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape { InsetRoundedRectangle(shape: self, amount: amount) }
}

@frozen public struct SafeAreaRegions: BitwiseCopyable, Equatable, Sendable, OptionSet {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let container = SafeAreaRegions(rawValue: 1)
    public static let keyboard = SafeAreaRegions(rawValue: 2)
    public static let all = SafeAreaRegions(rawValue: .max)
}

@MainActor @preconcurrency public protocol Scene {
    associatedtype Body : Scene
    @SceneBuilder @MainActor @preconcurrency var body: Self.Body { get }
}

@resultBuilder public struct SceneBuilder {
    public static func buildBlock<each Content>(_ content: repeat each Content) -> some Scene where repeat each Content : Scene {
        SceneList<repeat each Content>(repeat each content)
    }
    public static func buildBlock<Content>(_ content: Content) -> Content where Content : Scene { content }
    public static func buildExpression<Content>(_ content: Content) -> Content where Content : Scene { content }
}

public struct SearchFieldPlacement: Sendable {
    public static var automatic: SearchFieldPlacement { SearchFieldPlacement() }
}

// Search activation: docs/spec/SwiftUI/Searchable.md.
@MainActor @preconcurrency public struct DismissSearchAction: Sendable {
    internal let session: SearchSession?
    internal let presentationRevision: Int
    public func callAsFunction() { session?.dismiss() }
}

extension EnvironmentValues {
    public var isSearching: Bool { self[SearchActiveKey.self] }
    public var dismissSearch: DismissSearchAction {
        DismissSearchAction(session: self[SearchSessionKey.self], presentationRevision: self[SearchPresentationRevisionKey.self])
    }
}

public struct Section<Parent, Content, Footer> {
    internal let header: Parent
    internal let content: Content
    public init(header: Parent, @ViewBuilder content: () -> Content) where Parent : View, Content : View, Footer == EmptyView { self.header = header; self.content = content() }
    public init(@ViewBuilder content: () -> Content) where Parent == EmptyView, Content : View, Footer == EmptyView { self.init(header: EmptyView(), content: content) }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Parent) where Parent : View, Content : View, Footer == EmptyView { self.init(header: header(), content: content) }
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) where Parent == Text, Content : View, Footer == EmptyView { self.init(header: Text(titleKey), content: content) }
    @_disfavoredOverload public init<S>(_ title: S, @ViewBuilder content: () -> Content) where Parent == Text, Content : View, Footer == EmptyView, S : StringProtocol { self.init(header: Text(title), content: content) }
}

public struct SegmentedPickerStyle: PickerStyle {
    public init() {}
}

public nonisolated protocol Shape: Sendable, Animatable, View {
    nonisolated func path(in rect: CGRect) -> Path
}

public protocol ShapeStyle : Sendable {}

@frozen public struct HierarchicalShapeStyle: ShapeStyle, BitwiseCopyable, Sendable {
    @usableFromInline internal let level: Int
}

extension ShapeStyle where Self == HierarchicalShapeStyle {
    public static var primary: HierarchicalShapeStyle { HierarchicalShapeStyle(level: 0) }
    public static var secondary: HierarchicalShapeStyle { HierarchicalShapeStyle(level: 1) }
}

extension ShapeStyle where Self == Color {
    public static var black: Color { Color(.black) }
    public static var clear: Color { Color.clear }
    public static var red: Color { Color.red }
    public static var white: Color { Color(.white) }
    public static var blue: Color { nashiUnimplemented("ShapeStyle.blue") }
    public static var brown: Color { nashiUnimplemented("ShapeStyle.brown") }
    public static var cyan: Color { nashiUnimplemented("ShapeStyle.cyan") }
    public static var gray: Color { nashiUnimplemented("ShapeStyle.gray") }
    public static var green: Color { nashiUnimplemented("ShapeStyle.green") }
    public static var indigo: Color { nashiUnimplemented("ShapeStyle.indigo") }
    public static var mint: Color { nashiUnimplemented("ShapeStyle.mint") }
    public static var orange: Color { nashiUnimplemented("ShapeStyle.orange") }
    public static var pink: Color { nashiUnimplemented("ShapeStyle.pink") }
    public static var purple: Color { nashiUnimplemented("ShapeStyle.purple") }
    public static var teal: Color { nashiUnimplemented("ShapeStyle.teal") }
    public static var yellow: Color { nashiUnimplemented("ShapeStyle.yellow") }
}

/// What a foreground style asks for, before the view it colors is known.
@usableFromInline internal enum ForegroundPaint: Hashable, Sendable {
    case red
    case fixed(UIColor)
    case level(Int)

    init(_ style: some ShapeStyle) {
        if let color = style as? Color {
            self = color.color.map(ForegroundPaint.fixed) ?? .red
        } else if let style = style as? HierarchicalShapeStyle {
            self = .level(style.level)
        } else {
            nashiUnimplemented("View.foregroundStyle(_:)")
        }
    }

    /// A level refers to the hierarchy of the style around it; only the first level of a color is known.
    func over(_ outer: ForegroundPaint?) -> ForegroundPaint {
        guard case let .level(level) = self else { return self }
        switch outer {
        case nil, .level: return self
        case let .some(color):
            guard level == 0 else { nashiUnimplemented("ShapeStyle.secondary of a color") }
            return color
        }
    }
}

private enum ForegroundPaintKey: EnvironmentKey {
    static let defaultValue: ForegroundPaint? = nil
}

extension EnvironmentValues {
    internal var foregroundPaint: ForegroundPaint? {
        get { self[ForegroundPaintKey.self] }
        set { self[ForegroundPaintKey.self] = newValue }
    }
}

public nonisolated struct Slider<Label, ValueLabel>: View where Label : View, ValueLabel : View {
    public nonisolated init<V>(value: Binding<V>, in bounds: ClosedRange<V> = 0...1, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V : BinaryFloatingPoint, V.Stride : BinaryFloatingPoint, Label == EmptyView, ValueLabel == EmptyView { self.init(value: value, in: bounds, step: nil, onEditingChanged: onEditingChanged) }
    public nonisolated init<V>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V : BinaryFloatingPoint, V.Stride : BinaryFloatingPoint, Label == EmptyView, ValueLabel == EmptyView { self.init(value: value, in: bounds, step: Optional(step), onEditingChanged: onEditingChanged) }
    private nonisolated init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride?, onEditingChanged: @escaping (Bool) -> Void) where V.Stride: BinaryFloatingPoint {
        let lower = Double(bounds.lowerBound), upper = Double(bounds.upperBound)
        readFraction = {
            let fraction = (Double(value.wrappedValue) - lower) / (upper - lower)
            return fraction.isNaN ? 0 : min(1, max(0, fraction))
        }
        writeFraction = { fraction in
            var result = lower + fraction * (upper - lower)
            if let step, step.isFinite, step > 0 {
                let increment = Double(step)
                result = lower + ((result - lower) / increment).rounded() * increment
            }
            guard result.isFinite else { return }
            value.wrappedValue = V(min(upper, max(lower, result)))
        }
        editing = onEditingChanged
    }
    internal let readFraction: () -> Double
    internal let writeFraction: (Double) -> Void
    internal let editing: (Bool) -> Void
    public var body: some View { return nashiUnimplemented("Slider.body", returning: EmptyView.self) }
}

@frozen public nonisolated struct Spacer: BitwiseCopyable, Sendable {
    public var minLength: CGFloat?
    public init(minLength: CGFloat? = nil) { self.minLength = minLength }
}

public struct StackNavigationViewStyle: NavigationViewStyle {
    public init() {}
}

@frozen @propertyWrapper public struct State<Value>: DynamicProperty {
    @usableFromInline internal var storage: StateStorage<Value>
    public init(initialValue value: Value) { storage = StateStorage(value) }
    public init(wrappedValue value: Value) { storage = StateStorage(value) }
    public var wrappedValue: Value { get { storage.read() } nonmutating set { storage.write(newValue) } }
    public var projectedValue: Binding<Value> {
        Binding(read: storage.read, write: storage.write, initial: storage.value, location: BindingLocation(root: storage))
    }
}

@frozen public struct StrokeStyle: Animatable, Equatable, Sendable {
    public init(lineWidth: CGFloat = 1, lineCap: CGLineCap = .butt, lineJoin: CGLineJoin = .miter, miterLimit: CGFloat = 10, dash: [CGFloat] = [], dashPhase: CGFloat = 0) {
        self.lineWidth = lineWidth
        self.lineCap = lineCap
        self.lineJoin = lineJoin
        self.miterLimit = miterLimit
        self.dash = dash
        self.dashPhase = dashPhase
    }
    public var lineWidth: CGFloat
    public var lineCap: CGLineCap
    public var lineJoin: CGLineJoin
    public var miterLimit: CGFloat
    public var dash: [CGFloat]
    public var dashPhase: CGFloat
}

@frozen public nonisolated struct Text: Equatable, @unchecked Sendable {
    @usableFromInline internal let content: String
    @usableFromInline internal let localized: LocalizedStringKey?
    @usableFromInline internal let table: String?
    @usableFromInline internal let bundle: Bundle?
    @usableFromInline internal var selectedFont: Font?? = nil
    @usableFromInline internal var emphasis = false
    @usableFromInline internal var weight: Font.Weight? = nil
    @usableFromInline internal var foreground: ForegroundPaint? = nil
    @_disfavoredOverload public init<S>(_ content: S) where S: StringProtocol { self.init(verbatim: String(content)) }
    public init(verbatim content: String) {
        self.content = content
        localized = nil
        table = nil
        bundle = nil
    }
    public init(_ key: LocalizedStringKey, tableName: String? = nil, bundle: Bundle? = nil, comment: StaticString? = nil) {
        content = key.key
        localized = key
        table = tableName
        self.bundle = bundle
    }
    public nonisolated func bold() -> Text {
        guard !emphasis, weight == nil else { return self }
        var result = self
        result.emphasis = true
        return result
    }
    public nonisolated func foregroundStyle<S>(_ style: S) -> Text where S : ShapeStyle {
        guard foreground == nil else { return self }
        var result = self
        result.foreground = ForegroundPaint(style)
        return result
    }
    public nonisolated func font(_ font: Font?) -> Text {
        guard selectedFont == nil else { return self }
        var result = self
        result.selectedFont = .some(font)
        return result
    }
    public nonisolated func fontWeight(_ weight: Font.Weight?) -> Text {
        guard !emphasis, self.weight == nil else { return self }
        var result = self
        result.weight = weight
        return result
    }
}

@frozen public enum TextAlignment: BitwiseCopyable, CaseIterable, Equatable, Hashable, Sendable {
    public static var allCases: [TextAlignment] { [.leading, .center, .trailing] }
    case center
    case leading
    case trailing
}

public nonisolated struct Toggle<Label>: View where Label : View {
    public nonisolated init(isOn: Binding<Bool>, @ViewBuilder label: () -> Label) { self.isOn = isOn; self.label = label() }
    internal let isOn: Binding<Bool>
    internal let label: Label
    public var body: some View { return nashiUnimplemented("Toggle.body", returning: EmptyView.self) }
}

@MainActor @preconcurrency public protocol ToolbarContent {
    associatedtype Body : ToolbarContent
    @ToolbarContentBuilder @MainActor @preconcurrency var body: Self.Body { get }
}

@resultBuilder public struct ToolbarContentBuilder {
    public static func buildBlock<Content>(_ content: Content) -> some ToolbarContent where Content : ToolbarContent { content }
    public static func buildExpression<Content>(_ content: Content) -> Content where Content : ToolbarContent { content }
}

public nonisolated struct ToolbarItem<ID, Content> where Content : View {
    internal let content: Content
    public nonisolated init(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) where ID == Void { self.content = content() }
}

public struct ToolbarItemPlacement {
    public static var automatic: ToolbarItemPlacement { ToolbarItemPlacement() }
}

@frozen public nonisolated struct TupleView<T> {
    public nonisolated init(_ value: T) { self.value = value }
    public var value: T
}

@MainActor @preconcurrency @propertyWrapper public struct UIApplicationDelegateAdaptor<DelegateType>: Sendable, DynamicProperty where DelegateType : NSObject, DelegateType : UIApplicationDelegate {
    @MainActor @preconcurrency public init(_ delegateType: DelegateType.Type = DelegateType.self) {
        AppDelegateStorage.register(delegateType)
    }
    @MainActor @preconcurrency public var wrappedValue: DelegateType { AppDelegateStorage.delegate() as! DelegateType }
}

@MainActor @preconcurrency open class UIHostingController<Content>: UIViewController where Content : View {
    private let engine: ViewEngine
    @MainActor @preconcurrency public init(rootView: Content) {
        engine = ViewEngine()
        self.rootView = rootView
        super.init(nibName: nil, bundle: nil)
    }
    internal init(rootView: Content, engine: ViewEngine) {
        self.engine = engine
        self.rootView = rootView
        super.init(nibName: nil, bundle: nil)
    }
    @MainActor @preconcurrency public required dynamic init?(coder aDecoder: NSCoder) { nashiUnimplemented("UIHostingController.init(coder:)") }
    @MainActor @preconcurrency public var rootView: Content { didSet {
        if let host = viewIfLoaded as? HostingView { host.root = rootView; host.setNeedsLayout() }
        else { engine.rootRevision = engine.nextRevision() }
    } }
    @MainActor @preconcurrency public init?(coder aDecoder: NSCoder, rootView: Content) { nashiUnimplemented("UIHostingController.init(coder:rootView:)") }
    // ViewCore H1 and H2: size proposals do not load the hosting view.
    @MainActor @preconcurrency public func sizeThatFits(in size: CGSize) -> CGSize {
        engine.refreshRoot?()
        return engine.sizeThatFits(rootView, proposal: size)
    }
    @MainActor @preconcurrency open override func loadView() {
        engine.controller = self
        view = HostingView(root: rootView, engine: engine)
    }
    @MainActor @preconcurrency open override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); view.setNeedsLayout() }
    @MainActor @preconcurrency open override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated) }
    @MainActor @preconcurrency open override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated) }
    @MainActor @preconcurrency open override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated) }
    @MainActor @preconcurrency open override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews() }
    @MainActor @preconcurrency open override func willMove(toParent parent: UIViewController?) { super.willMove(toParent: parent) }
    @MainActor @preconcurrency open override func didMove(toParent parent: UIViewController?) { super.didMove(toParent: parent) }
}

@frozen public struct VerticalAlignment: BitwiseCopyable, Equatable, Sendable {
    @usableFromInline internal let fraction: CGFloat
    public static let top = VerticalAlignment(fraction: 0.0)
    public static let center = VerticalAlignment(fraction: 0.5)
    public static let bottom = VerticalAlignment(fraction: 1.0)
}

@MainActor @preconcurrency public protocol View {
    associatedtype Body: View
    @ViewBuilder var body: Body { get }
}

@resultBuilder public struct ViewBuilder {
    public static func buildEither<TrueContent: View>(first: TrueContent) -> AnyView { AnyView(first, branch: 0) }
    public static func buildEither<FalseContent: View>(second: FalseContent) -> AnyView { AnyView(second, branch: 1) }
    public static func buildExpression<Content: View>(_ content: Content) -> Content { content }
    public static func buildBlock() -> EmptyView { EmptyView() }
    public static func buildBlock<Content>(_ content: Content) -> Content where Content : View { content }
    public static func buildBlock<each Content>(_ content: repeat each Content) -> TupleView<(repeat each Content)> where repeat each Content : View { TupleView((repeat each content)) }
    public static func buildIf<Content>(_ content: Content?) -> Content? where Content : View { content }
    public static func buildLimitedAvailability<Content>(_ content: Content) -> AnyView where Content : View { AnyView(content) }
}

@MainActor @preconcurrency public protocol ViewModifier {
    associatedtype Body : View
    typealias Content = _ViewModifier_Content<Self>
    @ViewBuilder @MainActor @preconcurrency func body(content: Content) -> Body
}

public nonisolated struct _ViewModifier_Content<Modifier: ViewModifier>: View {
    internal let owner: WeakNode
    @_spi(NashiImplementation) public var body: Never { return nashiUnimplemented("_ViewModifier_Content.body") }
}

public extension ViewModifier where Body == Never {
    @MainActor @preconcurrency func body(content: Content) -> Body { return nashiUnimplemented("ViewModifier.body(content:)") }
}

@frozen public nonisolated struct VStack<Content> where Content : View {
    @usableFromInline internal let alignment: HorizontalAlignment
    @usableFromInline internal let content: Content
    @usableFromInline internal let spacing: CGFloat?
    public nonisolated init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) { self.alignment = alignment; self.content = content(); self.spacing = spacing }
}

public nonisolated struct WindowGroup<Content>: Scene where Content : View {
    internal let makeContent: () -> Content
    @_disfavoredOverload public nonisolated init(@ViewBuilder content: () -> Content) {
        let value = content()
        makeContent = { value }
    }
    public nonisolated init(@ViewBuilder makeContent: @escaping () -> Content) { self.makeContent = makeContent }
    public var body: some Scene { return nashiUnimplemented("WindowGroup.body", returning: WindowGroup<EmptyView>.self) }
}

@frozen public nonisolated struct ZStack<Content> where Content : View {
    @usableFromInline internal let alignment: Alignment
    @usableFromInline internal let content: Content
    public nonisolated init(alignment: Alignment = .center, @ViewBuilder content: () -> Content) { self.alignment = alignment; self.content = content() }
}

public extension View {
    nonisolated func animation(_ animation: Animation?) -> some View { AppearanceEffectView(content: self, effect: .animation(animation)) }
    nonisolated func aspectRatio(_ aspectRatio: CGFloat? = nil, contentMode: ContentMode) -> some View { LayoutModifierView(content: self, operation: .aspect(aspectRatio, contentMode)) }
    @_disfavoredOverload nonisolated func background<Background>(_ background: Background, alignment: Alignment = .center) -> some View where Background : View { LayeredLayoutView(content: self, background: background, alignment: alignment) }
    nonisolated func background<S>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View where S : ShapeStyle { StyleLayoutView(content: self, style: style, edges: edges) }
    nonisolated func background<V>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View where V : View { LayeredLayoutView(content: self, background: content(), alignment: alignment) }
    nonisolated func blur(radius: CGFloat, opaque: Bool = false) -> some View { BlurLayoutView(content: self, radius: radius, opaque: opaque) }
    nonisolated func colorScheme(_ colorScheme: ColorScheme) -> some View { environment(\.colorScheme, colorScheme) }
    nonisolated func tint(_ tint: Color?) -> some View { environment(\.tint, tint) }
    nonisolated func contentShape<S>(_ shape: S, eoFill: Bool = false) -> some View where S : Shape { ContentShapeLayoutView(content: self, shape: shape, eoFill: eoFill) }
    nonisolated func disabled(_ disabled: Bool) -> some View { AppearanceEffectView(content: self, effect: .disabled(disabled)) }
    nonisolated func environment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, _ value: V) -> some View { EnvironmentValueView(content: self, keyPath: keyPath, value: value) }
    nonisolated func equatable() -> EquatableView<Self> where Self : Equatable { EquatableView(content: self) }
    nonisolated func flipsForRightToLeftLayoutDirection(_ enabled: Bool) -> some View { AppearanceEffectView(content: self, effect: .flips(enabled)) }
    nonisolated func font(_ font: Font?) -> some View { environment(\.font, font) }
    nonisolated func foregroundStyle<S>(_ style: S) -> some View where S : ShapeStyle {
        let paint = ForegroundPaint(style)
        return transformEnvironment(\.foregroundPaint) { $0 = paint.over($0) }
    }
    nonisolated func frame(width: CGFloat? = nil, height: CGFloat? = nil, alignment: Alignment = .center) -> some View { LayoutModifierView(content: self, operation: .frame(AxisConstraint(fixed: width), AxisConstraint(fixed: height), alignment)) }
    nonisolated func frame(minWidth: CGFloat? = nil, idealWidth: CGFloat? = nil, maxWidth: CGFloat? = nil, minHeight: CGFloat? = nil, idealHeight: CGFloat? = nil, maxHeight: CGFloat? = nil, alignment: Alignment = .center) -> some View { LayoutModifierView(content: self, operation: .frame(AxisConstraint(minimum: minWidth, ideal: idealWidth, maximum: maxWidth), AxisConstraint(minimum: minHeight, ideal: idealHeight, maximum: maxHeight), alignment)) }
    nonisolated func hidden() -> some View { LayoutModifierView(content: self, operation: .hidden) }
    nonisolated func id<ID>(_ id: ID) -> some View where ID : Hashable { IdentityView(content: self, id: id) }
    nonisolated func ignoresSafeArea(_ regions: SafeAreaRegions = .all, edges: Edge.Set = .all) -> some View { LayoutModifierView(content: self, operation: .safe(regions, edges)) }
    nonisolated func listStyle<S>(_ style: S) -> some View where S : ListStyle { ListStyleView(content: self, style: style) }
    nonisolated func modifier<T>(_ modifier: T) -> ModifiedContent<Self, T> { ModifiedContent(content: self, modifier: modifier) }
    nonisolated func multilineTextAlignment(_ alignment: TextAlignment) -> some View { environment(\.multilineTextAlignment, alignment) }
    nonisolated func navigationBarTitle(_ titleKey: LocalizedStringKey) -> some View { NavigationTitleView(content: self, title: Text(titleKey)) }
    @_disfavoredOverload nonisolated func navigationBarTitle<S>(_ title: S) -> some View where S : StringProtocol { NavigationTitleView(content: self, title: Text(title)) }
    nonisolated func navigationDestination<D, C>(for data: D.Type, @ViewBuilder destination: @escaping (D) -> C) -> some View where D : Hashable, C : View { NavigationDestinationView(content: self, destination: destination) }
    nonisolated func navigationTitle(_ titleKey: LocalizedStringKey) -> some View { NavigationTitleView(content: self, title: Text(titleKey)) }
    @_disfavoredOverload nonisolated func navigationTitle<S>(_ title: S) -> some View where S : StringProtocol { NavigationTitleView(content: self, title: Text(title)) }
    nonisolated func navigationViewStyle<S>(_ style: S) -> some View where S : NavigationViewStyle { NavigationViewStyleView(content: self, style: style) }
    nonisolated func offset(_ offset: CGSize) -> some View { AppearanceEffectView(content: self, effect: .offset(offset)) }
    nonisolated func offset(x: CGFloat = 0, y: CGFloat = 0) -> some View { offset(CGSize(width: x, height: y)) }
    nonisolated func onAppear(perform action: (() -> Void)? = nil) -> some View { AppearanceView(content: self, appear: action, disappear: nil) }
    nonisolated func onChange<V>(of value: V, initial: Bool = false, _ action: @escaping (V, V) -> Void) -> some View where V : Equatable { ChangeView(content: self, value: value, initial: initial, usesPreviousAction: false, action: action) }
    nonisolated func onChange<V>(of value: V, initial: Bool = false, _ action: @escaping () -> Void) -> some View where V : Equatable { ChangeView(content: self, value: value, initial: initial, usesPreviousAction: false, action: { _, _ in action() }) }
    nonisolated func onChange<V>(of value: V, perform action: @escaping (V) -> Void) -> some View where V : Equatable { ChangeView(content: self, value: value, initial: false, usesPreviousAction: true, action: { _, new in action(new) }) }
    nonisolated func onDisappear(perform action: (() -> Void)? = nil) -> some View { AppearanceView(content: self, appear: nil, disappear: action) }
    nonisolated func onPreferenceChange<K>(_ key: K.Type = K.self, perform action: @escaping (K.Value) -> Void) -> some View where K : PreferenceKey, K.Value : Equatable { PreferenceObserver<Self, K>(content: self, action: action) }
    nonisolated func onReceive<P>(_ publisher: P, perform action: @escaping (P.Output) -> Void) -> some View where P : Publisher, P.Failure == Never { ReceiveView(content: self, publisher: publisher, action: action) }
    nonisolated func onTapGesture(count: Int = 1, perform action: @escaping () -> Void) -> some View { TapLayoutView(content: self, count: count, action: .gesture(action), isButton: false) }
    nonisolated func opacity(_ opacity: Double) -> some View { AppearanceEffectView(content: self, effect: .opacity(opacity)) }
    @_disfavoredOverload nonisolated func overlay<Overlay>(_ overlay: Overlay, alignment: Alignment = .center) -> some View where Overlay : View { LayeredLayoutView(content: self, background: overlay, alignment: alignment, inFront: true) }
    nonisolated func overlay<S>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View where S : ShapeStyle { StyleLayoutView(content: self, style: style, edges: edges, inFront: true) }
    nonisolated func padding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> some View { LayoutModifierView(content: self, operation: .padding(EdgeInsets(top: edges.contains(.top) ? length ?? 16 : 0, leading: edges.contains(.leading) ? length ?? 16 : 0, bottom: edges.contains(.bottom) ? length ?? 16 : 0, trailing: edges.contains(.trailing) ? length ?? 16 : 0))) }
    nonisolated func padding(_ length: CGFloat) -> some View { padding(.all, length) }
    nonisolated func padding(_ insets: EdgeInsets) -> some View { LayoutModifierView(content: self, operation: .padding(insets)) }
    nonisolated func pickerStyle<S>(_ style: S) -> some View where S : PickerStyle { PickerStyleLayoutView(content: self, style: style) }
    nonisolated func preference<K>(key: K.Type = K.self, value: K.Value) -> some View where K : PreferenceKey { PreferenceView<Self, K>(content: self, value: value) }
    nonisolated func previewLayout(_ value: PreviewLayout) -> some View { nashiUnimplemented("View.previewLayout(_:)") }
    nonisolated func progressViewStyle<S>(_ style: S) -> some View where S : ProgressViewStyle { ProgressStyleLayoutView(content: self, style: style) }
    nonisolated func refreshable(action: @escaping @Sendable () async -> Void) -> some View { RefreshableView(content: self, action: action) }
    nonisolated func searchable(text: Binding<String>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil) -> some View { SearchableView(content: self, text: text, prompt: prompt) }
    nonisolated func searchable(text: Binding<String>, placement: SearchFieldPlacement = .automatic, prompt: LocalizedStringKey) -> some View { SearchableView(content: self, text: text, prompt: Text(prompt)) }
    nonisolated func searchable<S>(text: Binding<String>, placement: SearchFieldPlacement = .automatic, prompt: S) -> some View where S : StringProtocol { SearchableView(content: self, text: text, prompt: Text(verbatim: String(prompt))) }
    nonisolated func sheet<Content>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) -> some View where Content : View { SheetView(presenter: self, binding: isPresented, onDismiss: onDismiss, content: content) }
    nonisolated func transformEnvironment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, transform: @escaping (inout V) -> Void) -> some View { EnvironmentView(content: self, keyPath: keyPath, transform: transform, closureOwner: EvaluationContext.closureOwner) }
    nonisolated func tag<V>(_ tag: V, includeOptional: Bool = true) -> some View where V : Hashable { TagLayoutView(content: self, tag: tag, includeOptional: includeOptional) }
    nonisolated func toolbar<Content>(@ToolbarContentBuilder content: () -> Content) -> some View where Content : ToolbarContent { NavigationToolbarView(content: self, toolbar: content()) }
}

public extension DynamicProperty {
    // D17 of docs/spec/SwiftUI/ViewCore.md.
    mutating func update() {}
}

public extension Shape {
    nonisolated var body: AnyView { AnyView(DefaultShapeBody(shape: self)) }
    nonisolated func fill<S>(_ content: S, style: FillStyle = FillStyle()) -> some View where S : ShapeStyle { PaintedShape(shape: self, paint: content, fill: style, stroke: nil) }
    nonisolated func stroke<S>(_ content: S, style: StrokeStyle) -> some View where S : ShapeStyle { PaintedShape(shape: self, paint: content, fill: nil, stroke: style) }
}

// WitnessInventory body_kind_* public observations establish these Never bodies.
public extension View where Body == Never {
    var body: Never { nashiUnimplemented("View.body") }
}

extension Divider: View {}
extension EquatableView: View {}
extension HStack: View {}
extension Image: View {}
extension Section: View where Parent: View, Content: View, Footer: View {}
extension Spacer: View {}
extension Text: View {}
extension VStack: View {}
extension ZStack: View {}

public extension ToolbarContent where Body == Never {
    var body: Never { nashiUnimplemented("ToolbarContent.body") }
}

extension ToolbarItem: ToolbarContent {}
extension Group: ToolbarContent where Content: ToolbarContent {}

public extension Scene where Body == Never {
    var body: Never { nashiUnimplemented("Scene.body") }
}

extension Group: Scene where Content: Scene {
    public init(@SceneBuilder content: () -> Content) { self.content = content() }
}

extension ModifiedContent: View where Content: View, Modifier: ViewModifier { public var body: Never { return nashiUnimplemented("ModifiedContent.body") } }

extension Never: View, Scene, ToolbarContent { public var body: Never { return nashiUnimplemented("Never.body") } }

extension PreferenceKey where Value: ExpressibleByNilLiteral {
    // D21 of docs/spec/SwiftUI/ViewCore.md.
    public static var defaultValue: Value { nil }
}

extension State where Value: ExpressibleByNilLiteral {
    public init() { self.init(wrappedValue: nil) }
}

extension AnyView: View { public var body: Never { return nashiUnimplemented("AnyView.body") } }

extension Color: View { public var body: Never { return nashiUnimplemented("Color.body") } }

extension ForEach: View where Content: View { public var body: Never { return nashiUnimplemented("ForEach.body") } }

extension GeometryReader: View { public var body: Never { return nashiUnimplemented("GeometryReader.body") } }

extension Group: View where Content: View { public var body: Never { return nashiUnimplemented("Group.body") } }

extension Optional: View where Wrapped: View { public var body: Never { return nashiUnimplemented("Optional.body") } }

extension TupleView: View { public var body: Never { return nashiUnimplemented("TupleView.body") } }

extension State: @unchecked Sendable where Value: Sendable {}

extension Binding: @unchecked Sendable where Value: Sendable {}

extension Binding: Identifiable where Value: Identifiable {
    public var id: Value.ID { wrappedValue.id }
}

extension ToolbarItem: Identifiable where ID: Hashable {
    public var id: ID { nashiUnimplemented("ToolbarItem.id") }
}

extension Binding: Sequence, Collection where Value: MutableCollection {
    public typealias Index = Value.Index
    public typealias Element = Binding<Value.Element>
    public typealias Indices = Value.Indices
    public typealias Iterator = IndexingIterator<Binding<Value>>

    public var startIndex: Value.Index { wrappedValue.startIndex }
    public var endIndex: Value.Index { wrappedValue.endIndex }
    public var indices: Value.Indices { wrappedValue.indices }
    public subscript(position: Value.Index) -> Binding<Value.Element> { Binding<Value.Element>(read: { read()[position] }, write: { var value = read(); value[position] = $0; write(value) }, initial: read()[position], location: location.projected(.index(BindingIndex(position)))) }
    public func formIndex(after i: inout Value.Index) { wrappedValue.formIndex(after: &i) }
    public func makeIterator() -> Iterator { IndexingIterator(_elements: self) }
    public func index(after i: Value.Index) -> Value.Index { wrappedValue.index(after: i) }
}

extension Binding: BidirectionalCollection where Value: MutableCollection & BidirectionalCollection {
    public func formIndex(before i: inout Value.Index) { wrappedValue.formIndex(before: &i) }
    public func index(before i: Value.Index) -> Value.Index { wrappedValue.index(before: i) }
}

extension Binding: RandomAccessCollection where Value: MutableCollection & RandomAccessCollection {
    public func index(_ i: Value.Index, offsetBy distance: Int) -> Value.Index { wrappedValue.index(i, offsetBy: distance) }
    public func distance(from start: Value.Index, to end: Value.Index) -> Int { wrappedValue.distance(from: start, to: end) }
}

extension Environment: @unchecked Sendable where Value: Sendable {}



public func withAnimation<Result>(_ animation: Animation? = .default, _ body: () throws -> Result) rethrows -> Result { try body() }

@freestanding(declaration) public macro Preview(_ name: String? = nil, @ViewBuilder body: @escaping @MainActor () -> any View) = #externalMacro(module: "NashiSwiftUIMacros", type: "PreviewMacro")

@freestanding(declaration) public macro Preview(_ name: String? = nil, traits: PreviewTrait<Preview.ViewTraits>, _ additionalTraits: PreviewTrait<Preview.ViewTraits>..., @ViewBuilder body: @escaping @MainActor () -> any View) = #externalMacro(module: "NashiSwiftUIMacros", type: "PreviewMacro")

@attached(accessor) @attached(peer, names: prefixed(__Key_)) public macro Entry() = #externalMacro(module: "NashiSwiftUIMacros", type: "EntryMacro")
