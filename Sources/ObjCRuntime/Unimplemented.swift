// SPDX-License-Identifier: Apache-2.0
// How the Objective-C sources of the module reach `nashiUnimplemented` (NashiUnimplemented.h).

internal import NashiRuntime

@_cdecl("_NashiObjectiveCUnimplemented")
internal func unimplementedFromObjectiveC(_ api: UnsafePointer<CChar>, _ file: UnsafePointer<CChar>, _ line: UInt) -> Never {
    nashiUnimplemented(String(cString: api), file: String(cString: file), line: line)
}
