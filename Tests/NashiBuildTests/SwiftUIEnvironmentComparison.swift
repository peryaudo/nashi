// SPDX-License-Identifier: Apache-2.0
import Glibc
import SwiftUI
import UIKit

private protocol Payload {}
private protocol BoundPayload: AnyObject {}
private final class Reference: Payload, BoundPayload {}
private struct Number: Payload { let value: Int }
private enum Choice: Payload { case number(Int), empty }

private struct Settings {
    let payload: any Payload
    let bound: any BoundPayload
    let reference: Reference
    let optional: (any Payload)?
    let metatype: Any.Type
    let directCallback: () -> Int
    let callback: (() -> Int)?
    let optionalBound: (any BoundPayload)?
    let optionalReference: Reference?
    let optionalMetatype: Any.Type?
}

private struct SettingsKey: EnvironmentKey {
    static var defaultValue: Settings {
        let reference = Reference()
        return Settings(payload: Number(value: 0), bound: reference,
                        reference: reference, optional: nil, metatype: Int.self,
                        directCallback: { 0 }, callback: nil, optionalBound: nil, optionalReference: nil, optionalMetatype: nil)
    }
}

private extension EnvironmentValues {
    var settings: Settings {
        get { self[SettingsKey.self] }
        set { self[SettingsKey.self] = newValue }
    }
}

private enum OpaqueCallback {
    case value(@convention(c) () -> Int, pthread_mutex_t)
}

private typealias TupleValue = (any Payload, any BoundPayload, @convention(c) () -> Int, pthread_mutex_t?, OpaqueCallback?)

private struct TupleKey: EnvironmentKey {
    static var defaultValue: TupleValue { (Number(value: 0), Reference(), { 0 }, nil, nil) }
}

private extension EnvironmentValues {
    var tupleValue: TupleValue {
        get { self[TupleKey.self] }
        set { self[TupleKey.self] = newValue }
    }
}

private struct OpaqueKey: EnvironmentKey {
    static var defaultValue: pthread_mutex_t { pthread_mutex_t() }
}

private extension EnvironmentValues {
    var opaqueValue: pthread_mutex_t {
        get { self[OpaqueKey.self] }
        set { self[OpaqueKey.self] = newValue }
    }
}

@MainActor private final class Counter {
    var count = 0
}

private struct Reader: View {
    @Environment(\.settings) var settings
    let counter: Counter
    var body: some View {
        counter.count += 1
        _ = settings
        return Color.clear
    }
}

private struct TupleReader: View {
    @Environment(\.tupleValue) var value
    let counter: Counter
    var body: some View {
        counter.count += 1
        _ = value
        return Color.clear
    }
}

private struct OpaqueReader: View {
    @Environment(\.opaqueValue) var value
    let counter: Counter
    var body: some View {
        counter.count += 1
        _ = value
        return Color.clear
    }
}

@main @MainActor struct EnvironmentComparison {
    static func main() {
        compareStructuredValue()
        compareTupleValue()
        compareOpaqueValue()
    }

    private static func compareStructuredValue() {
        let counter = Counter()
        let reader = Reader(counter: counter)
        let reference = Reference()
        let differentReference = Reference()
        let baseCallback: () -> Int = { 0 }
        func settings(_ payload: any Payload, optional: (any Payload)? = nil,
                      bound: Reference = reference, object: Reference = reference,
                      metatype: Any.Type = Int.self, directCallback: @escaping () -> Int = baseCallback,
                      callback: (() -> Int)? = nil,
                      optionalBound: (any BoundPayload)? = nil, optionalReference: Reference? = nil,
                      optionalMetatype: Any.Type? = nil) -> Settings {
            Settings(payload: payload, bound: bound, reference: object,
                     optional: optional, metatype: metatype, directCallback: directCallback, callback: callback,
                     optionalBound: optionalBound, optionalReference: optionalReference,
                     optionalMetatype: optionalMetatype)
        }
        let initial = settings(Number(value: 1))
        let host = UIHostingController(rootView: reader.environment(\.settings, initial))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        precondition(counter.count > 0)
        func assign(_ next: Settings, changes: Bool, line: UInt = #line) {
            let before = counter.count
            host.rootView = reader.environment(\.settings, next)
            window.layoutIfNeeded()
            precondition(counter.count == before + (changes ? 1 : 0),
                         "Unexpected body count at line \(line): \(before) -> \(counter.count)")
        }
        assign(settings(Number(value: 2)), changes: true)
        assign(settings(Number(value: 2)), changes: false)
        assign(settings(reference), changes: true)
        assign(settings(reference), changes: false)
        assign(settings(differentReference), changes: true)
        assign(settings(differentReference), changes: false)
        assign(settings(Choice.number(3)), changes: true)
        assign(settings(Choice.number(3)), changes: false)
        assign(settings(Choice.empty), changes: true)
        assign(settings(Choice.empty), changes: false)
        assign(settings(Choice.empty, optional: Number(value: 4)), changes: true)
        assign(settings(Choice.empty, optional: Number(value: 4)), changes: false)
        assign(settings(Choice.empty, optional: reference), changes: true)
        assign(settings(Choice.empty, optional: reference), changes: false)
        assign(settings(Choice.empty, optional: Choice.number(5)), changes: true)
        assign(settings(Choice.empty, optional: Choice.number(5)), changes: false)
        assign(settings(Choice.empty), changes: true)
        assign(settings(Choice.empty, bound: differentReference), changes: true)
        assign(settings(Choice.empty, bound: differentReference), changes: false)
        assign(settings(Choice.empty), changes: true)
        assign(settings(Choice.empty, object: differentReference), changes: true)
        assign(settings(Choice.empty, object: differentReference), changes: false)
        assign(settings(Choice.empty), changes: true)
        assign(settings(Choice.empty, metatype: String.self), changes: true)
        assign(settings(Choice.empty, metatype: String.self), changes: false)
        assign(settings(Choice.empty), changes: true)
        assign(settings(Choice.empty, optionalBound: reference), changes: true)
        assign(settings(Choice.empty, optionalBound: reference), changes: false)
        assign(settings(Choice.empty, optionalBound: differentReference), changes: true)
        assign(settings(Choice.empty), changes: true)
        assign(settings(Choice.empty, optionalReference: reference), changes: true)
        assign(settings(Choice.empty, optionalReference: reference), changes: false)
        assign(settings(Choice.empty, optionalReference: differentReference), changes: true)
        assign(settings(Choice.empty), changes: true)
        assign(settings(Choice.empty, optionalMetatype: Int.self), changes: true)
        assign(settings(Choice.empty, optionalMetatype: Int.self), changes: false)
        assign(settings(Choice.empty, optionalMetatype: String.self), changes: true)
        assign(settings(Choice.empty), changes: true)
        let callback: () -> Int = { 1 }
        let otherCallback: () -> Int = { 2 }
        assign(settings(Choice.empty, callback: callback), changes: true)
        assign(settings(Choice.empty, callback: callback), changes: false)
        assign(settings(Choice.empty, callback: otherCallback), changes: true)
        assign(settings(Choice.empty, callback: nil), changes: true)
        assign(settings(Choice.empty, directCallback: callback), changes: true)
        assign(settings(Choice.empty, directCallback: callback), changes: false)
        assign(settings(Choice.empty, directCallback: otherCallback), changes: true)
    }

    private static func compareTupleValue() {
        let counter = Counter()
        let reader = TupleReader(counter: counter)
        let reference = Reference()
        let callback: @convention(c) () -> Int = { 1 }
        let otherCallback: @convention(c) () -> Int = { 2 }
        let host = UIHostingController(rootView: reader.environment(\.tupleValue, (Number(value: 1), reference, callback, nil, nil)))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        precondition(counter.count > 0)
        func assign(_ next: TupleValue, changes: Bool, line: UInt = #line) {
            let before = counter.count
            host.rootView = reader.environment(\.tupleValue, next)
            window.layoutIfNeeded()
            precondition(counter.count == before + (changes ? 1 : 0),
                         "Unexpected tuple body count at line \(line): \(before) -> \(counter.count)")
        }
        let withNumber: TupleValue = (Number(value: 2), reference, callback, nil, nil)
        let withChoice: TupleValue = (Choice.number(2), reference, callback, nil, nil)
        let withOtherCallback: TupleValue = (Choice.number(2), reference, otherCallback, nil, nil)
        assign(withNumber, changes: true)
        assign(withNumber, changes: false)
        assign(withChoice, changes: true)
        assign(withChoice, changes: false)
        assign(withOtherCallback, changes: true)
        assign(withOtherCallback, changes: false)
        let withOpaque: TupleValue = (Choice.number(2), reference, otherCallback, pthread_mutex_t(), nil)
        assign(withOpaque, changes: true)
        assign(withOpaque, changes: true)
        let withOpaqueCallback: TupleValue = (
            Choice.number(2), reference, otherCallback, nil, .value(callback, pthread_mutex_t()))
        assign(withOpaqueCallback, changes: true)
        assign(withOpaqueCallback, changes: true)
    }

    private static func compareOpaqueValue() {
        // The imported C union has storage but no reflectable children.
        precondition(MemoryLayout<pthread_mutex_t>.size > 0)
        precondition(Mirror(reflecting: pthread_mutex_t()).children.isEmpty)
        let counter = Counter()
        let reader = OpaqueReader(counter: counter)
        let host = UIHostingController(rootView: reader.environment(\.opaqueValue, pthread_mutex_t()))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        precondition(counter.count > 0)
        for _ in 0..<2 {
            let before = counter.count
            host.rootView = reader.environment(\.opaqueValue, pthread_mutex_t())
            window.layoutIfNeeded()
            precondition(counter.count == before + 1, "An opaque value must invalidate the reader")
        }
    }
}
