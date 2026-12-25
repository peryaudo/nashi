// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/AppStorage.md.

import Foundation
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

@frozen @propertyWrapper public struct AppStorage<Value>: DynamicProperty {
    public var wrappedValue: Value {
        get { nashiUnimplemented("AppStorage.wrappedValue") }
        nonmutating set { nashiUnimplemented("AppStorage.wrappedValue") }
    }

    public var projectedValue: Binding<Value> { nashiUnimplemented("AppStorage.projectedValue") }
}

extension AppStorage: @unchecked Sendable {}

extension AppStorage {
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Bool {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Int {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Double {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == String {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == URL {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Data {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    @available(iOS 18.0, *)
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value == Date {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value: RawRepresentable, Value.RawValue == Int {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
    public init(wrappedValue: Value, _ key: String, store: UserDefaults? = nil) where Value: RawRepresentable, Value.RawValue == String {
        nashiUnimplemented("AppStorage.init(wrappedValue:_:store:)")
    }
}

extension AppStorage where Value: ExpressibleByNilLiteral {
    public init(_ key: String, store: UserDefaults? = nil) where Value == Bool? {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == Int? {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == Double? {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == String? {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == URL? {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    public init(_ key: String, store: UserDefaults? = nil) where Value == Data? {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    @available(iOS 18.0, *)
    public init(_ key: String, store: UserDefaults? = nil) where Value == Date? {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    @available(iOS 15.0, *)
    public init<R>(_ key: String, store: UserDefaults? = nil) where Value == R?, R: RawRepresentable, R.RawValue == Int {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
    @available(iOS 15.0, *)
    public init<R>(_ key: String, store: UserDefaults? = nil) where Value == R?, R: RawRepresentable, R.RawValue == String {
        nashiUnimplemented("AppStorage.init(_:store:)")
    }
}

public extension View {
    nonisolated func defaultAppStorage(_ store: UserDefaults) -> some View {
        nashiUnimplemented("View.defaultAppStorage(_:)", returning: Self.self)
    }
}

public extension Scene {
    nonisolated func defaultAppStorage(_ store: UserDefaults) -> some Scene {
        nashiUnimplemented("Scene.defaultAppStorage(_:)", returning: Self.self)
    }
}
