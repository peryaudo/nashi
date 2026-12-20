// SPDX-License-Identifier: Apache-2.0
// Signatures are recorded in api-docs/SwiftUI.json and docs/spec/SwiftUI/FirstAppInventory.md.
import CoreGraphics
internal import NashiRuntime

@MainActor @preconcurrency public protocol View {
    associatedtype Body: View
    @ViewBuilder @MainActor @preconcurrency var body: Body { get }
}

extension Never: View {
    public var body: Never { nashiUnimplemented("Never.body") }
}

@frozen nonisolated public struct EmptyView: View, Sendable, BitwiseCopyable {
    public nonisolated init() {}
    public var body: Never { nashiUnimplemented("EmptyView.body") }
}

@resultBuilder public struct ViewBuilder {
    public static func buildBlock() -> EmptyView { EmptyView() }
    public static func buildBlock<Content>(_ content: Content) -> Content { content }
}

@MainActor public struct Preview: Sendable {
    public enum ViewTraits {}
}

@MainActor public struct PreviewTrait<T>: Sendable {
    public static func fixedLayout(width: CGFloat, height: CGFloat) -> PreviewTrait<T> where T == Preview.ViewTraits {
        nashiUnimplemented("PreviewTrait.fixedLayout(width:height:)")
    }
}

@freestanding(declaration)
public macro Preview(_ name: String? = nil, @ViewBuilder body: @escaping @MainActor () -> any View)
    = #externalMacro(module: "NashiSwiftUIMacros", type: "PreviewMacro")

@freestanding(declaration)
public macro Preview(_ name: String? = nil, traits: PreviewTrait<Preview.ViewTraits>,
                     _ additionalTraits: PreviewTrait<Preview.ViewTraits>...,
                     @ViewBuilder body: @escaping @MainActor () -> any View)
    = #externalMacro(module: "NashiSwiftUIMacros", type: "PreviewMacro")
