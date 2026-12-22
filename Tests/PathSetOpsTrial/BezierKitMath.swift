// SPDX-License-Identifier: Apache-2.0
// Compiled into the BezierKit module: on the Nashi target its imports of CoreGraphics and
// Foundation do not bring the C math functions into scope, which it uses without a prefix.
@_exported import Glibc
