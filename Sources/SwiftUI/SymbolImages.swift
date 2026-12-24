// SPDX-License-Identifier: Apache-2.0

// Declarations: docs/spec/SwiftUI/SymbolImages.md.

import Foundation
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

extension Image {
    public enum Scale: Sendable {
        case small
        case medium
        case large
    }

    public init(systemName: String) { nashiUnimplemented("Image.init(systemName:)") }
    public init(systemName: String, variableValue: Double?) { nashiUnimplemented("Image.init(systemName:variableValue:)") }
}

extension EnvironmentValues {
    public var imageScale: Image.Scale {
        get { nashiUnimplemented("EnvironmentValues.imageScale") }
        set { nashiUnimplemented("EnvironmentValues.imageScale") }
    }
}

public extension View {
    nonisolated func imageScale(_ scale: Image.Scale) -> some View {
        return nashiUnimplemented("View.imageScale(_:)", returning: EmptyView.self)
    }
}

public nonisolated struct Label<Title, Icon>: View where Title : View, Icon : View {
    public nonisolated init(@ViewBuilder title: () -> Title, @ViewBuilder icon: () -> Icon) {
        nashiUnimplemented("Label.init(title:icon:)")
    }
    public var body: some View { return nashiUnimplemented("Label.body", returning: EmptyView.self) }
}

extension Label where Title == Text, Icon == Image {
    public nonisolated init(_ titleKey: LocalizedStringKey, systemImage name: String) {
        nashiUnimplemented("Label.init(_:systemImage:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, systemImage name: String) where S : StringProtocol {
        nashiUnimplemented("Label.init(_:systemImage:)")
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, systemImage name: String) {
        nashiUnimplemented("Label.init(_:systemImage:)")
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, image name: String) {
        nashiUnimplemented("Label.init(_:image:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, image name: String) where S : StringProtocol {
        nashiUnimplemented("Label.init(_:image:)")
    }
}
