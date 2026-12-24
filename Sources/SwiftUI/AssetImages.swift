// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/AssetImages.md.

import Foundation
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

extension Image {
    public enum TemplateRenderingMode: Equatable, Hashable, Sendable {
        case template
        case original
    }

    public enum Interpolation: Equatable, Hashable, Sendable {
        case none
        case low
        case medium
        case high
    }

    public init(_ name: String, bundle: Bundle? = nil) {
        nashiUnimplemented("Image.init(_:bundle:)")
    }

    public func renderingMode(_ renderingMode: Image.TemplateRenderingMode?) -> Image {
        nashiUnimplemented("Image.renderingMode(_:)")
    }

    public func interpolation(_ interpolation: Image.Interpolation) -> Image {
        nashiUnimplemented("Image.interpolation(_:)")
    }
}

public extension View {
    nonisolated func scaledToFit() -> some View {
        nashiUnimplemented("View.scaledToFit()", returning: EmptyView.self)
    }

    nonisolated func scaledToFill() -> some View {
        nashiUnimplemented("View.scaledToFill()", returning: EmptyView.self)
    }

    nonisolated func aspectRatio(_ aspectRatio: CGSize, contentMode: ContentMode) -> some View {
        nashiUnimplemented("View.aspectRatio(_:contentMode:)", returning: EmptyView.self)
    }
}
