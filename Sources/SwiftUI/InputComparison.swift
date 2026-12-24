// SPDX-License-Identifier: Apache-2.0

@_spi(Reflection) import Swift
import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

// The Swift standard library's raw reflection operations bypass CustomReflectable.
// Their Swift calling conventions are declared in ReflectionMirror.swift and OutputStream.swift.
private typealias ReflectionNameFree = @convention(c) (UnsafePointer<CChar>?) -> Void

@_silgen_name("swift_reflectionMirror_displayStyle")
private func reflectionStyle<T>(_ value: T) -> CChar

@_silgen_name("swift_reflectionMirror_count")
private func reflectionCount<T>(_ value: T, type: Any.Type) -> Int

@_silgen_name("swift_reflectionMirror_subscript")
private func reflectionChild<T>(of value: T, type: Any.Type, index: Int,
                                outName: UnsafeMutablePointer<UnsafePointer<CChar>?>,
                                outFreeFunc: UnsafeMutablePointer<ReflectionNameFree?>) -> Any

@_silgen_name("swift_EnumCaseName")
private func reflectionEnumCase<T>(_ value: T) -> UnsafePointer<CChar>?

private func storedChild(_ value: Any, at index: Int) -> (label: String?, value: Any) {
    var name: UnsafePointer<CChar>?
    var free: ReflectionNameFree?
    let child = reflectionChild(of: value, type: type(of: value), index: index,
                                outName: &name, outFreeFunc: &free)
    defer { free?(name) }
    return (name.flatMap { String(validatingCString: $0) }, child)
}

private struct ReflectionField<Value> { let value: Value }

private func metadataKind<T>(_: T.Type) -> _MetadataKind? {
    var result: _MetadataKind?
    _forEachField(of: ReflectionField<T>.self) { _, _, _, kind in
        result = kind
        return false
    }
    return result
}

internal func isFunction<T>(_ type: T.Type) -> Bool { metadataKind(type) == .function }

private func hasFunctionPayload(_ value: Any) -> Bool {
    let dynamicType = type(of: value)
    if isFunction(dynamicType) { return true }
    let style = UnicodeScalar(Int(reflectionStyle(value)))
    guard style == "e" || style == "t" else { return false }
    return (0..<reflectionCount(value, type: type(of: value))).contains {
        hasFunctionPayload(storedChild(value, at: $0).value)
    }
}

private func sameFieldBytes<T, F>(_ lhs: T, _ rhs: T, offset: Int, type: F.Type) -> Bool {
    guard offset >= 0, offset <= MemoryLayout<T>.size,
          MemoryLayout<F>.size <= MemoryLayout<T>.size - offset else { return false }
    let range = offset..<(offset + MemoryLayout<F>.size)
    return withUnsafeBytes(of: lhs) { left in
        withUnsafeBytes(of: rhs) { right in
            left[range].elementsEqual(right[range])
        }
    }
}

private func compareDynamicRepresentation(_ lhs: Any, _ rhs: Any) -> (same: Bool, hasPadding: Bool) {
    guard type(of: lhs) == type(of: rhs) else { return (false, false) }
    func compare<T>(_: T.Type) -> (same: Bool, hasPadding: Bool) {
        guard metadataKind(T.self) != .existential,
              let lhs = lhs as? T, let rhs = rhs as? T else { return (false, false) }
        return compareRepresentation(lhs, rhs)
    }
    let dynamicType = type(of: lhs)
    return compare(dynamicType)
}

// Raw enum storage can preserve a function that reflection reabstracts.
// Before accepting matching bytes, ensure the other payload fields are comparable.
private func hasComparablePayload(_ value: Any) -> Bool {
    let dynamicType = type(of: value)
    if isFunction(dynamicType) { return true }
    let style = UnicodeScalar(Int(reflectionStyle(value)))
    if style == "e" || style == "t" {
        if style == "e", reflectionEnumCase(value) == nil { return false }
        return (0..<reflectionCount(value, type: dynamicType)).allSatisfy {
            hasComparablePayload(storedChild(value, at: $0).value)
        }
    }
    return compareDynamicRepresentation(value, value).same
}

private func compareRepresentation<T>(_ lhs: T, _ rhs: T) -> (same: Bool, hasPadding: Bool) {
    if let lhs = lhs as? Any.Type, let rhs = rhs as? Any.Type {
        return (lhs == rhs, false)
    }
    if T.self is AnyObject.Type {
        return ((lhs as AnyObject) === (rhs as AnyObject), false)
    }
    guard let kind = metadataKind(T.self) else { return (false, false) }
    if kind == .existential {
        return compareDynamicRepresentation(lhs as Any, rhs as Any)
    }
    if kind != .struct && kind != .tuple {
        guard kind == .function || kind == .enum || kind == .optional || kind == .opaque else {
            return (false, false)
        }
        if kind == .enum || kind == .optional {
            guard hasComparablePayload(lhs) else { return (false, false) }
        }
        return (sameFieldBytes(lhs, rhs, offset: 0, type: T.self), false)
    }
    let count = reflectionCount(lhs, type: T.self)
    guard count > 0 || MemoryLayout<T>.size == 0 else { return (false, false) }
    var index = 0
    var same = true
    var hasPadding = false
    var end = 0
    let complete = _forEachField(of: T.self) { _, offset, type, kind in
        guard index < count else { return false }
        defer { index += 1 }
        func compare<F>(_: F.Type) {
            guard offset >= 0, offset <= MemoryLayout<T>.size,
                  MemoryLayout<F>.size <= MemoryLayout<T>.size - offset else { same = false; return }
            if offset > end { hasPadding = true }
            end = offset + MemoryLayout<F>.size
            // Reflection loads non-strong reference storage correctly. Only compare
            // raw field bytes when a function may be reabstracted by reflection.
            let left = storedChild(lhs, at: index).value
            let right = storedChild(rhs, at: index).value
            if kind == .function || ((kind == .enum || kind == .optional) && hasFunctionPayload(left)) {
                same = same && (kind == .function || hasComparablePayload(left))
                    && sameFieldBytes(lhs, rhs, offset: offset, type: F.self)
                return
            }
            // Existential storage has its own layout. Reflect the concrete values
            // without repacking them into the declared protocol field type.
            let comparison: (same: Bool, hasPadding: Bool)
            if kind == .existential || kind == .existentialMetatype {
                comparison = compareDynamicRepresentation(left, right)
            } else {
                guard let left = left as? F, let right = right as? F else { same = false; return }
                comparison = compareRepresentation(left, right)
            }
            same = same && comparison.same
            hasPadding = hasPadding || comparison.hasPadding
        }
        compare(type)
        return same
    }
    guard complete, index == count else { return (false, hasPadding) }
    return (same, hasPadding || end < MemoryLayout<T>.size)
}

private func sameRepresentation<T>(_ lhs: T, _ rhs: T) -> Bool {
    compareRepresentation(lhs, rhs).same
}

internal enum FirstComparison {
    case none, state, input
}

private func compareReferenceBacked<T>(_ lhs: Any, _ rhs: Any, type: T.Type, firstComparison: FirstComparison) -> Bool? {
    guard !_isPOD(T.self), let lhs = lhs as? T, let rhs = rhs as? T else { return nil }
    guard firstComparison != .none else { return true }
    let comparison = compareRepresentation(lhs, rhs)
    // The first comparison of a nontrivial value with an alignment gap refreshes the body.
    return comparison.same && !comparison.hasPadding
}

// Compare stored function representations before reflection can reabstract them.
private func functionFields<T>(_ lhs: Any, _ rhs: Any, type: T.Type, firstInputComparison: Bool) -> [Int: Bool]? {
    let kind = metadataKind(T.self)
    guard kind == .struct || kind == .tuple,
          let lhs = lhs as? T, let rhs = rhs as? T else { return nil }
    var result: [Int: Bool] = [:]
    var index = 0
    let count = reflectionCount(lhs, type: T.self)
    guard count > 0 || MemoryLayout<T>.size == 0 else { return nil }
    let complete = _forEachField(of: T.self) { _, offset, type, kind in
        guard index < count else { return false }
        defer { index += 1 }
        if kind == .function {
            result[index] = sameFieldBytes(lhs, rhs, offset: offset, type: type)
        } else if kind == .enum || kind == .optional {
            let left = storedChild(lhs, at: index).value
            if !(left is any Equatable) && hasFunctionPayload(left) {
                if hasComparablePayload(left) && sameFieldBytes(lhs, rhs, offset: offset, type: type) {
                    result[index] = true
                } else if firstInputComparison {
                    result[index] = false
                }
            }
        }
        return true
    }
    return complete && index == count ? result : nil
}

private func equalFunction<T>(_ lhs: Any, _ rhs: Any, type: T.Type) -> Bool {
    guard let lhs = lhs as? T, let rhs = rhs as? T else { return false }
    return isFunction(T.self) && sameRepresentation(lhs, rhs)
}

private func compareEnumPayload<T>(_ lhs: Any, _ rhs: Any, type: T.Type, firstInputComparison: Bool) -> Bool? {
    guard let lhs = lhs as? T, let rhs = rhs as? T, !(lhs is any Equatable), hasFunctionPayload(lhs) else { return nil }
    if sameRepresentation(lhs, rhs) { return true }
    return firstInputComparison ? false : nil
}

internal func equalEnvironmentValue<Value>(_ lhs: Value, _ rhs: Value, structural: Bool = false) -> Bool {
    if isFunction(Value.self) || (!(lhs is any Equatable) && hasFunctionPayload(lhs)) {
        if sameRepresentation(lhs, rhs) { return true }
    }
    return equal(lhs, rhs, structural: structural)
}

internal func equal(_ lhs: Any, _ rhs: Any, structural: Bool = false, firstComparison: FirstComparison = .none) -> Bool {
    let dynamicType = type(of: lhs)
    guard dynamicType == type(of: rhs) else { return false }
    if let lhs = lhs as? Any.Type, let rhs = rhs as? Any.Type { return lhs == rhs }
    if let lhs = lhs as? AnyKeyPath, let rhs = rhs as? AnyKeyPath { return lhs == rhs }
    if let lhs = lhs as? WeakNode, let rhs = rhs as? WeakNode { return lhs.value === rhs.value }
    if firstComparison == .input, let assignment = lhs as? any InitialInputRefresh,
       assignment.requiresInitialRefresh { return false }
    // Rectangle-backed paths compare their compact value on the first update as well.
    if let lhs = lhs as? Path, let rhs = rhs as? Path,
       lhs.representation == .rectangle, rhs.representation == .rectangle {
        return lhs == rhs
    }
    if let lhs = lhs as? NavigationPath, let rhs = rhs as? NavigationPath { return lhs == rhs }
    if let lhs = lhs as? Color, let rhs = rhs as? Color {
        // Reference-backed values compare their object first (ViewCore V8).
        if firstComparison == .input, case .uiColor(let a) = lhs.storage, case .uiColor(let b) = rhs.storage, a !== b { return false }
        return lhs == rhs
    }
    if let lhs = lhs as? any MountProperty { return lhs.sameInput(as: rhs) }
    if let lhs = lhs as? any ExternalMountProperty { return lhs.sameInput(as: rhs) }
    var semanticEqual = false
    // The first comparison of Equatable view inputs compares their fields, including
    // dynamic properties by their inputs rather than the identity of their storage.
    if let comparable = lhs as? any Equatable, !(firstComparison == .input && lhs is any View) {
        func compare<T: Equatable>(_ lhs: T) -> Bool {
            guard let rhs = rhs as? T else { return false }
            return lhs == rhs
        }
        semanticEqual = compare(comparable)
        if !structural || !semanticEqual { return semanticEqual }
        // Reference-backed Equatable values compare their representation once, then their equality.
        if let same = compareReferenceBacked(lhs, rhs, type: dynamicType, firstComparison: firstComparison) { return same }
        if lhs is any BinaryInteger || lhs is any BinaryFloatingPoint || lhs is Bool {
            return true
        }
    }
    let style = UnicodeScalar(Int(reflectionStyle(lhs)))
    switch style {
    case "c": return (lhs as AnyObject) === (rhs as AnyObject)
    case "e":
        guard let a = reflectionEnumCase(lhs), let b = reflectionEnumCase(rhs),
              String(validatingCString: a) == String(validatingCString: b) else { return false }
        if let same = compareEnumPayload(lhs, rhs, type: dynamicType, firstInputComparison: firstComparison != .none) { return same }
    case "s", "t": break
    default: return semanticEqual || equalFunction(lhs, rhs, type: dynamicType)
    }
    let count = reflectionCount(lhs, type: dynamicType)
    guard count == reflectionCount(rhs, type: type(of: rhs)) else { return false }
    guard let functions = style == "s" || style == "t" ? functionFields(lhs, rhs, type: dynamicType, firstInputComparison: firstComparison != .none) : [:] else { return false }
    for index in 0..<count {
        if let same = functions[index] {
            guard same else { return false }
            continue
        }
        let a = storedChild(lhs, at: index), b = storedChild(rhs, at: index)
        guard a.label == b.label, equal(a.value, b.value, structural: structural, firstComparison: firstComparison) else { return false }
    }
    return true
}
