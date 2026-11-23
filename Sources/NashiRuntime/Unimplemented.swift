// SPDX-License-Identifier: Apache-2.0

/// The one-line report printed when an unimplemented API is reached.
///
/// The host recognizes this line in the crash output and reports the API name to the
/// controlling `nashi` command.
public func nashiUnimplementedMessage(api: String, file: String, line: UInt) -> String {
    "nashi: unimplemented API reached: \(api) (declared at \(file):\(line))"
}

/// The body of a declared but unimplemented API.
///
/// Pass the qualified name of the API, for example `nashiUnimplemented("UIView.layoutSubviews()")`.
/// Prints the report and crashes immediately. It never returns, so it fits any return type.
public func nashiUnimplemented(_ api: String, file: String = #fileID, line: UInt = #line) -> Never {
    fatalError(nashiUnimplementedMessage(api: api, file: file, line: line))
}
