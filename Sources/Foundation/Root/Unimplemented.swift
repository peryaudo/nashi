// SPDX-License-Identifier: Apache-2.0
// How Foundation's Objective-C sources reach `nashiUnimplemented` (NashiUnimplemented.h).

internal import NashiRuntime

@_cdecl("_NashiFoundationUnimplemented")
internal func unimplementedFromObjectiveC(_ api: UnsafePointer<CChar>, _ file: UnsafePointer<CChar>, _ line: UInt) -> Never {
    nashiUnimplemented(String(cString: api), file: String(cString: file), line: line)
}
